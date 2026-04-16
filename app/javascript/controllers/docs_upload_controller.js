import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["progress", "bar"]

  connect() {
    this.onInitialize = (e) => this.showProgress(e)
    this.onProgress = (e) => this.updateBar(e)
    this.onEnd = () => this.resetBar()
    this.element.addEventListener("direct-upload:initialize", this.onInitialize)
    this.element.addEventListener("direct-upload:progress", this.onProgress)
    this.element.addEventListener("direct-upload:end", this.onEnd)
  }

  disconnect() {
    this.element.removeEventListener("direct-upload:initialize", this.onInitialize)
    this.element.removeEventListener("direct-upload:progress", this.onProgress)
    this.element.removeEventListener("direct-upload:end", this.onEnd)
  }

  showProgress() {
    if (this.hasProgressTarget) this.progressTarget.classList.remove("hidden")
  }

  updateBar(event) {
    const { progress } = event.detail
    if (this.hasBarTarget) this.barTarget.style.width = `${progress}%`
  }

  resetBar() {
    if (this.hasBarTarget) this.barTarget.style.width = "0%"
  }
}
