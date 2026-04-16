import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = {
    url: String,
    param: { type: String, default: "ids" }
  }

  connect() {
    const hasHandle = this.element.querySelector("[data-sortable-handle]")
    this.sortable = Sortable.create(this.element, {
      ...(hasHandle ? { handle: "[data-sortable-handle]" } : {}),
      animation: 150,
      onEnd: () => this.persist()
    })
  }

  disconnect() {
    if (this.sortable) this.sortable.destroy()
  }

  async persist() {
    const ids = [...this.element.children]
      .map((el) => el.dataset.sortableItemId)
      .filter(Boolean)

    const key = `${this.paramValue}[]`
    const body = new URLSearchParams()
    ids.forEach((id) => body.append(key, id))

    const token = document.querySelector('meta[name="csrf-token"]')?.content
    await fetch(this.urlValue, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": token,
        "Content-Type": "application/x-www-form-urlencoded",
        Accept: "text/html"
      },
      body,
      credentials: "same-origin"
    })
  }
}
