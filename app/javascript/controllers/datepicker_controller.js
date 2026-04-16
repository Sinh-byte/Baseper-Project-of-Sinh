import { Controller } from "@hotwired/stimulus"
import flatpickr from "flatpickr"

export default class extends Controller {
  connect() {
    this.fp = flatpickr(this.element, {
      dateFormat: "Y-m-d",
      allowInput: true
    })
  }

  disconnect() {
    if (this.fp) this.fp.destroy()
  }
}
