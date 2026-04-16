import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "panel", "label"]

  connect() {
    this.boundClose = this.closeIfOutside.bind(this)
  }

  toggle(event) {
    event.preventDefault()
    event.stopPropagation()
    const opening = this.panelTarget.classList.contains("hidden")
    if (opening) {
      document.addEventListener("click", this.boundClose)
    } else {
      document.removeEventListener("click", this.boundClose)
    }
    this.panelTarget.classList.toggle("hidden")
  }

  closeIfOutside(event) {
    if (!this.element.contains(event.target)) {
      this.panelTarget.classList.add("hidden")
      document.removeEventListener("click", this.boundClose)
    }
  }

  pick(event) {
    event.preventDefault()
    const btn = event.currentTarget
    const id = btn.dataset.userId != null ? btn.dataset.userId : ""
    this.inputTarget.value = id
    this.labelTarget.textContent = btn.dataset.label || "Unassigned"
    this.panelTarget.classList.add("hidden")
    document.removeEventListener("click", this.boundClose)
  }

  disconnect() {
    document.removeEventListener("click", this.boundClose)
  }
}
