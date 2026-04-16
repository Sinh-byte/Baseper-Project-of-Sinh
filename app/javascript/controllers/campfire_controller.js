import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

let sharedCableConsumer

function cableConsumer() {
  if (!sharedCableConsumer) sharedCableConsumer = createConsumer()
  return sharedCableConsumer
}

export default class extends Controller {
  static targets = [
    "messages",
    "scroll",
    "input",
    "form",
    "file",
    "typing",
    "loadSentinel",
    "loadCursor"
  ]

  static values = {
    chatId: Number,
    projectId: Number,
    accountSlug: String,
    olderUrl: String,
    currentUserId: Number
  }

  connect() {
    this.scrollToBottom({ instant: true })
    this.subscription = cableConsumer().subscriptions.create(
      { channel: "ChatChannel", chat_id: this.chatIdValue },
      {
        received: (data) => this.receive(data)
      }
    )
    this.typingTimeout = null
    this.typingHideTimeout = null
    this.loadObserver = null
    this.setupInfiniteScroll()
    this.debouncedTyping = this.debounce(() => this.sendTyping(), 400)
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
    if (this.loadObserver) {
      this.loadObserver.disconnect()
    }
  }

  receive(data) {
    if (!data || !data.type) return

    if (data.type === "message" && data.html) {
      const wrap = document.createElement("div")
      wrap.innerHTML = data.html.trim()
      const node = wrap.firstElementChild
      if (node && this.hasMessagesTarget) {
        this.messagesTarget.appendChild(node)
        this.scrollToBottom()
      }
      this.hideTyping()
      return
    }

    if (data.type === "typing") {
      if (data.user_id === this.currentUserIdValue) return
      this.showTyping(data.user_name || "Someone")
    }
  }

  showTyping(name) {
    if (!this.hasTypingTarget) return
    this.typingTarget.textContent = `${name} is typing…`
    this.typingTarget.classList.remove("hidden")
    clearTimeout(this.typingHideTimeout)
    this.typingHideTimeout = setTimeout(() => this.hideTyping(), 3000)
  }

  hideTyping() {
    if (!this.hasTypingTarget) return
    this.typingTarget.classList.add("hidden")
    this.typingTarget.textContent = ""
  }

  sendTyping() {
    if (this.subscription) {
      this.subscription.perform("typing", {})
    }
  }

  onInput() {
    this.resizeInput()
    this.debouncedTyping()
  }

  onKeydown(event) {
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      if (this.hasFormTarget) {
        this.formTarget.requestSubmit()
      }
    }
  }

  resizeInput() {
    if (!this.hasInputTarget) return
    const el = this.inputTarget
    el.style.height = "auto"
    el.style.height = `${Math.min(el.scrollHeight, 200)}px`
  }

  scrollToBottom({ instant } = {}) {
    if (!this.hasScrollTarget) return
    const el = this.scrollTarget
    el.scrollTo({
      top: el.scrollHeight,
      behavior: instant ? "auto" : "smooth"
    })
  }

  afterSubmit(event) {
    if (!event.detail?.success) return
    if (this.hasInputTarget) {
      this.inputTarget.value = ""
      this.resizeInput()
    }
    if (this.hasFileTarget) {
      this.fileTarget.value = ""
    }
    this.scrollToBottom()
  }

  pickFile() {
    if (this.hasFileTarget) this.fileTarget.click()
  }

  onPaste(event) {
    const items = event.clipboardData?.items
    if (!items || !this.hasFileTarget) return
    const files = []
    for (const item of items) {
      if (item.kind === "file") {
        const f = item.getAsFile()
        if (f) files.push(f)
      }
    }
    if (files.length) {
      event.preventDefault()
      this.addFilesToInput(files)
    }
  }

  onDrop(event) {
    event.preventDefault()
    if (!this.hasFileTarget) return
    const files = Array.from(event.dataTransfer?.files || []).filter((f) => f.type.startsWith("image/"))
    if (files.length) this.addFilesToInput(files)
  }

  onDragOver(event) {
    event.preventDefault()
  }

  addFilesToInput(files) {
    const input = this.fileTarget
    const dt = new DataTransfer()
    for (const f of input.files) dt.items.add(f)
    for (const f of files) dt.items.add(f)
    input.files = dt.files
  }

  setupInfiniteScroll() {
    if (!this.hasLoadSentinelTarget || !this.hasLoadCursorTarget) return
    const beforeId = this.loadCursorTarget.dataset.beforeId
    if (!beforeId) return

    this.loadObserver = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting && !this.loadingOlder) {
            this.loadOlder()
          }
        })
      },
      { root: this.scrollTarget, rootMargin: "80px", threshold: 0 }
    )
    this.loadObserver.observe(this.loadSentinelTarget)
  }

  async loadOlder() {
    const beforeId = this.loadCursorTarget?.dataset.beforeId
    if (!beforeId || this.loadingOlder) return

    this.loadingOlder = true
    try {
      const token = document.querySelector('meta[name="csrf-token"]')?.content
      const url = new URL(this.olderUrlValue, window.location.origin)
      url.searchParams.set("before_id", beforeId)

      const response = await fetch(url.toString(), {
        headers: {
          Accept: "text/vnd.turbo-stream.html",
          "X-CSRF-Token": token,
          "X-Requested-With": "XMLHttpRequest"
        },
        credentials: "same-origin"
      })

      if (!response.ok) return

      const html = await response.text()
      const Turbo = window.Turbo
      if (Turbo?.renderStreamMessage) {
        Turbo.renderStreamMessage(html)
      }
    } finally {
      this.loadingOlder = false
    }
  }

  debounce(fn, ms) {
    let t
    return () => {
      clearTimeout(t)
      t = setTimeout(fn, ms)
    }
  }
}
