import { Controller } from "@hotwired/stimulus"
import Tribute from "tributejs"

export default class extends Controller {
  static values = { url: String }

  connect() {
    this.boundInit = (event) => this.setupTribute(event.target)
    this.element.addEventListener("trix-initialize", this.boundInit)
    const trix = this.element.querySelector("trix-editor")
    if (trix?.editor) this.setupTribute(trix)
  }

  disconnect() {
    this.element.removeEventListener("trix-initialize", this.boundInit)
    if (this.tribute && this.attachedTo) {
      this.tribute.detach(this.attachedTo)
    }
  }

  async setupTribute(trixEditor) {
    if (!trixEditor || this.tribute) return

    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const response = await fetch(this.urlValue, {
      headers: {
        Accept: "application/json",
        "X-Requested-With": "XMLHttpRequest",
        ...(token ? { "X-CSRF-Token": token } : {})
      },
      credentials: "same-origin"
    })
    if (!response.ok) return

    const users = await response.json()
    const values = users.map((u) => ({
      key: u.key || u.name,
      value: u.value || u.name,
      id: u.id
    }))

    this.tribute = new Tribute({
      values,
      lookup: "key",
      fillAttr: "value",
      allowSpaces: true,
      menuItemTemplate: (item) => `<span>${item.original.key}</span>`,
      selectTemplate: (item) => `@${item.original.key}`
    })

    this.tribute.attach(trixEditor)
    this.attachedTo = trixEditor
  }
}
