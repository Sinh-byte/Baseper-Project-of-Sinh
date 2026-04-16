import { Controller } from "@hotwired/stimulus"

function yAt(x) {
  const xf = Math.max(0, Math.min(100, Number(x)))
  const xn = xf / 100
  return Math.sin(Math.PI * xn) ** 2 * 100
}

export default class extends Controller {
  static targets = ["svg", "dot"]

  static values = {
    url: String,
    width: { type: Number, default: 200 },
    height: { type: Number, default: 64 },
    pad: { type: Number, default: 6 },
    x: { type: Number, default: 50 },
    editable: { type: Boolean, default: false }
  }

  connect() {
    if (!this.editableValue) return

    this.dragging = false
    this.dragStartX = this.xValue
    this.lastX = this.xValue
    this.onMove = this.handleMove.bind(this)
    this.onUp = this.handleUp.bind(this)
  }

  startDrag(event) {
    if (!this.editableValue) return
    event.preventDefault()
    this.dragging = true
    this.dragStartX = this.xValue
    this.lastX = this.xValue
    const id = event.pointerId
    try {
      this.dotTarget.setPointerCapture(id)
    } catch (_) {
      /* ignore */
    }
    window.addEventListener("pointermove", this.onMove)
    window.addEventListener("pointerup", this.onUp)
    window.addEventListener("pointercancel", this.onUp)
    this.dotTarget.style.cursor = "grabbing"
  }

  handleMove(event) {
    if (!this.dragging) return
    const svg = this.svgTarget
    const rect = svg.getBoundingClientRect()
    const relX = (event.clientX - rect.left) / rect.width
    const xPct = Math.max(0, Math.min(100, relX * 100))
    this.lastX = xPct
    this.placeDot(xPct)
  }

  async handleUp(event) {
    if (!this.dragging) return
    this.dragging = false
    window.removeEventListener("pointermove", this.onMove)
    window.removeEventListener("pointerup", this.onUp)
    window.removeEventListener("pointercancel", this.onUp)
    this.dotTarget.style.cursor = "grab"
    try {
      this.dotTarget.releasePointerCapture(event.pointerId)
    } catch (_) {
      /* ignore */
    }

    const xPct = this.lastX
    this.xValue = xPct

    if (Math.abs(xPct - this.dragStartX) < 0.25) return

    await this.persist(xPct)
  }

  placeDot(xPct) {
    const yPct = yAt(xPct)
    const w = this.widthValue
    const h = this.heightValue
    const pad = this.padValue
    const px = pad + (xPct / 100) * (w - 2 * pad)
    const py = h - pad - (yPct / 100) * (h - 2 * pad)
    this.dotTarget.setAttribute("cx", px)
    this.dotTarget.setAttribute("cy", py)
  }

  async persist(xPct) {
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const prevX = this.dragStartX

    const body = new URLSearchParams()
    body.append("hill_chart_point[x_position]", String(xPct))

    const res = await fetch(this.urlValue, {
      method: "POST",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
        Accept: "application/json",
        "X-CSRF-Token": token || "",
        "X-Requested-With": "XMLHttpRequest"
      },
      credentials: "same-origin",
      body
    })

    if (!res.ok) return

    if (prevX != null && Math.abs(prevX - xPct) > 0.1) {
      this.addGhostCircle(prevX)
    }
    this.dragStartX = xPct
  }

  addGhostCircle(xPct) {
    const yPct = yAt(xPct)
    const w = this.widthValue
    const h = this.heightValue
    const pad = this.padValue
    const px = pad + (xPct / 100) * (w - 2 * pad)
    const py = h - pad - (yPct / 100) * (h - 2 * pad)
    const circle = document.createElementNS("http://www.w3.org/2000/svg", "circle")
    circle.setAttribute("cx", px)
    circle.setAttribute("cy", py)
    circle.setAttribute("r", "4")
    circle.setAttribute("fill", "rgb(99 102 241)")
    circle.setAttribute("opacity", "0.28")
    this.svgTarget.insertBefore(circle, this.dotTarget)
  }
}
