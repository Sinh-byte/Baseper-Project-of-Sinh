import { Controller } from "@hotwired/stimulus"

// Debounced GET to turbo-frame global_search_results (header dropdown).
export default class extends Controller {
  static targets = ["form", "input", "frame"]
  static values = { delay: { type: Number, default: 320 } }

  connect() {
    this.timeout = null
    this.boundFrameLoad = this.onFrameLoad.bind(this)
    document.addEventListener("turbo:frame-load", this.boundFrameLoad)
  }

  disconnect() {
    if (this.timeout) clearTimeout(this.timeout)
    document.removeEventListener("turbo:frame-load", this.boundFrameLoad)
  }

  onFrameLoad(event) {
    const frame = event.target
    if (!frame || frame.id !== "global_search_results") return
    frame.classList.remove("hidden")
  }

  hideResults() {
    const frame = document.getElementById("global_search_results")
    if (!frame) return
    frame.innerHTML = ""
    frame.classList.add("hidden")
  }

  debounce() {
    if (this.timeout) clearTimeout(this.timeout)
    const q = this.inputTarget.value.trim()
    if (q.length < 2) {
      this.timeout = setTimeout(() => this.hideResults(), 0)
      return
    }
    this.timeout = setTimeout(() => this.formTarget.requestSubmit(), this.delayValue)
  }

  clear() {
    this.inputTarget.value = ""
    this.hideResults()
  }
}
