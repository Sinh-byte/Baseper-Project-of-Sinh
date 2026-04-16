import { Controller } from "@hotwired/stimulus"

// Smooth strikethrough + fade when marking a todo complete, then apply Turbo Stream.
export default class extends Controller {
  static values = {
    toggleUrl: String
  }

  async markComplete(event) {
    event.preventDefault()
    event.stopPropagation()

    this.element.classList.add("todo-row--completing")
    await this.delay(420)

    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const res = await fetch(this.toggleUrlValue, {
      method: "PATCH",
      headers: {
        Accept: "text/vnd.turbo-stream.html",
        "X-CSRF-Token": token || "",
        "X-Requested-With": "XMLHttpRequest"
      },
      credentials: "same-origin"
    })

    this.element.classList.remove("todo-row--completing")

    if (!res.ok) return

    const html = await res.text()
    const Turbo = window.Turbo
    if (Turbo?.renderStreamMessage) Turbo.renderStreamMessage(html)
  }

  delay(ms) {
    return new Promise((resolve) => setTimeout(resolve, ms))
  }
}
