import { Controller } from "@hotwired/stimulus"
import { Calendar } from "@fullcalendar/core"
import dayGridPlugin from "@fullcalendar/daygrid"
import timeGridPlugin from "@fullcalendar/timegrid"
import listPlugin from "@fullcalendar/list"
import interactionPlugin from "@fullcalendar/interaction"

export default class extends Controller {
  static targets = ["calendarHost"]
  static values = {
    eventsUrl: String,
    newEventUrl: String,
    eventUrlTemplate: String,
    readonly: { type: Boolean, default: false }
  }

  connect() {
    this.dialog = document.getElementById("schedule_event_dialog")
    this.frame = document.getElementById("schedule_event_modal")
    this.onFrameLoad = this.onFrameLoad.bind(this)
    if (this.frame) this.frame.addEventListener("turbo:frame-load", this.onFrameLoad)

    const readonly = this.readonlyValue
    const calOpts = {
      plugins: [dayGridPlugin, timeGridPlugin, listPlugin, interactionPlugin],
      initialView: "dayGridMonth",
      headerToolbar: {
        left: "prev,next today",
        center: "title",
        right: "dayGridMonth,timeGridWeek,timeGridDay,listWeek"
      },
      height: "auto",
      editable: !readonly,
      selectable: false,
      dayMaxEvents: true,
      events: this.loadEvents.bind(this),
      eventContent: this.renderEventContent.bind(this)
    }
    if (!readonly) {
      calOpts.dateClick = (info) => this.openNewEvent(info)
      calOpts.eventDrop = (info) => this.persistEventMove(info)
      calOpts.eventResize = (info) => this.persistEventMove(info)
    }
    this.calendar = new Calendar(this.calendarHostTarget, calOpts)

    this.calendar.render()
  }

  disconnect() {
    if (this.frame) this.frame.removeEventListener("turbo:frame-load", this.onFrameLoad)
    if (this.calendar) this.calendar.destroy()
  }

  onFrameLoad() {
    if (this.dialog && this.frame?.innerHTML?.trim()) this.dialog.showModal()
  }

  closeModal() {
    if (this.dialog) this.dialog.close()
    if (this.frame) this.frame.innerHTML = ""
  }

  async loadEvents(fetchInfo, successCallback, failureCallback) {
    try {
      const url = new URL(this.eventsUrlValue, window.location.origin)
      url.searchParams.set("start", fetchInfo.startStr)
      url.searchParams.set("end", fetchInfo.endStr)
      const res = await fetch(url.toString(), {
        headers: { Accept: "application/json", "X-Requested-With": "XMLHttpRequest" }
      })
      if (!res.ok) throw new Error(res.statusText)
      const data = await res.json()
      successCallback(data)
    } catch (e) {
      failureCallback(e)
    }
  }

  renderEventContent(arg) {
    if (arg.event.extendedProps?.kind === "todo") {
      return {
        html: `<div class="flex items-center gap-1 px-0.5" title="${this.escapeHtml(arg.event.title)}"><span class="inline-block h-2 w-2 shrink-0 rounded-full bg-slate-500"></span><span class="truncate text-[10px] leading-tight text-slate-600">${this.escapeHtml(arg.event.title)}</span></div>`
      }
    }
    return undefined
  }

  escapeHtml(str) {
    const d = document.createElement("div")
    d.textContent = str || ""
    return d.innerHTML
  }

  openNewEvent(info) {
    const url = new URL(this.newEventUrlValue, window.location.origin)
    if (info.allDay) {
      url.searchParams.set("starts_at", info.dateStr)
    } else {
      url.searchParams.set("starts_at", info.date.toISOString())
      const end = new Date(info.date.getTime() + 60 * 60 * 1000)
      url.searchParams.set("ends_at", end.toISOString())
      url.searchParams.set("all_day", "false")
    }
    if (this.frame) this.frame.src = url.toString()
  }

  eventUrlFor(id) {
    return this.eventUrlTemplateValue.replace("/events/0", `/events/${id}`)
  }

  async persistEventMove(info) {
    const id = info.event.id
    if (String(id).startsWith("todo-")) {
      info.revert()
      return
    }

    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const end = info.event.end || info.event.start

    const body = {
      event: {
        starts_at: info.event.start.toISOString(),
        ends_at: end.toISOString(),
        all_day: info.event.allDay
      }
    }

    const res = await fetch(this.eventUrlFor(id), {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": token,
        "Content-Type": "application/json",
        Accept: "application/json"
      },
      body: JSON.stringify(body),
      credentials: "same-origin"
    })

    if (!res.ok) {
      info.revert()
    }
  }
}
