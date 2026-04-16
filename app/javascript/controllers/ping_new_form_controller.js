import { Controller } from "@hotwired/stimulus"

// Shows group title field when multiple teammates are checked.
export default class extends Controller {
  static targets = ["title", "titleWrap"]

  connect() {
    this.element.addEventListener("change", () => this.sync())
    this.sync()
  }

  sync() {
    const boxes = this.element.querySelectorAll('input[name="user_ids[]"]:checked')
    const n = boxes.length
    if (!this.hasTitleTarget || !this.hasTitleWrapTarget) return

    if (n > 1) {
      this.titleWrapTarget.classList.remove("opacity-50")
      this.titleTarget.disabled = false
    } else {
      this.titleWrapTarget.classList.add("opacity-50")
      this.titleTarget.disabled = true
      this.titleTarget.value = ""
    }
  }
}
