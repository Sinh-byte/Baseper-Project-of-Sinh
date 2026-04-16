import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["colorInput", "emojiInput", "emojiPreview"]

  connect() {
    if (this.hasColorInputTarget && this.colorInputTarget.value) {
      this.syncPreviewFromFields()
    }
  }

  pickColor(event) {
    const color = event.currentTarget.dataset.color
    if (!color || !this.hasColorInputTarget) return
    this.colorInputTarget.value = color
  }

  pickEmoji(event) {
    const emoji = event.currentTarget.dataset.emoji
    if (!emoji || !this.hasEmojiInputTarget) return
    this.emojiInputTarget.value = emoji
    if (this.hasEmojiPreviewTarget) {
      this.emojiPreviewTarget.textContent = emoji
    }
  }

  syncPreviewFromFields() {
    if (this.hasEmojiInputTarget && this.hasEmojiPreviewTarget && this.emojiInputTarget.value) {
      this.emojiPreviewTarget.textContent = this.emojiInputTarget.value
    }
  }
}
