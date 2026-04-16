import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = { syncUrl: String }
  static targets = ["list"]

  connect() {
    this.sortables = []
    this.listTargets.forEach((el) => {
      this.sortables.push(
        Sortable.create(el, {
          group: "docs-tree",
          animation: 150,
          draggable: "[data-draggable]",
          onEnd: (evt) => this.onEnd(evt)
        })
      )
    })
  }

  disconnect() {
    this.sortables.forEach((s) => s.destroy())
  }

  async onEnd(evt) {
    if (evt.from === evt.to && evt.oldIndex === evt.newIndex) return
    await this.sync(evt.from)
    if (evt.from !== evt.to) await this.sync(evt.to)
  }

  async sync(listEl) {
    const containerId = listEl.dataset.containerId || ""
    const items = [...listEl.querySelectorAll("[data-draggable]")].map((li) => ({
      kind: li.dataset.kind,
      id: li.dataset.id
    }))
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const response = await fetch(this.syncUrlValue, {
      method: "POST",
      headers: {
        "X-CSRF-Token": token,
        "Content-Type": "application/json",
        Accept: "text/vnd.turbo-stream.html, */*;q=0.1"
      },
      body: JSON.stringify({ container_id: containerId || null, items }),
      credentials: "same-origin"
    })

    if (!response.ok) return

    const text = await response.text()
    if (text && window.Turbo && typeof window.Turbo.renderStreamMessage === "function") {
      window.Turbo.renderStreamMessage(text)
    }
  }
}
