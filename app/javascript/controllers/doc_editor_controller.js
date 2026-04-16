import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { saveUrl: String }
  static targets = ["titleField", "status"]

  connect() {
    this.timer = null
    this.boundSchedule = () => this.scheduleSave()
    this.element.addEventListener("trix-change", this.boundSchedule)
    if (this.hasTitleFieldTarget) {
      this.titleFieldTarget.addEventListener("input", this.boundSchedule)
    }
  }

  disconnect() {
    this.element.removeEventListener("trix-change", this.boundSchedule)
    if (this.hasTitleFieldTarget) {
      this.titleFieldTarget.removeEventListener("input", this.boundSchedule)
    }
    if (this.timer) clearTimeout(this.timer)
  }

  scheduleSave() {
    if (this.timer) clearTimeout(this.timer)
    this.timer = setTimeout(() => this.save(), 5000)
  }

  async save() {
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const bodyInput = this.element.querySelector('input[name="doc[body]"]')
    const payload = { doc: {} }
    if (bodyInput) payload.doc.body = bodyInput.value
    if (this.hasTitleFieldTarget) payload.doc.title = this.titleFieldTarget.value
    const cv = this.element.querySelector('input[type="checkbox"][name="doc[client_visible]"]')
    if (cv) payload.doc.client_visible = cv.checked

    const res = await fetch(this.saveUrlValue, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": token,
        "Content-Type": "application/json",
        Accept: "application/json"
      },
      body: JSON.stringify(payload),
      credentials: "same-origin"
    })

    if (this.hasStatusTarget) {
      this.statusTarget.textContent = res.ok ? "Saved" : "Save failed"
      setTimeout(() => {
        this.statusTarget.textContent = ""
      }, 2000)
    }
  }
}
