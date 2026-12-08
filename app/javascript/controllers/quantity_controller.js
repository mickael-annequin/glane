import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    this.timer = null
    this.interval = null
  }

  increment() {
    this.inputTarget.stepUp()
  }

  decrement() {
    this.inputTarget.stepDown()
  }

  startIncrement(event) {
    this.startHold(event, () => this.increment())
  }

  startDecrement(event) {
    this.startHold(event, () => this.decrement())
  }

  startHold(event, action) {
    if (event.button !== 0) return

    this.stopHold()
    event.preventDefault()

    action()

    this.timer = setTimeout(() => {
      this.interval = setInterval(action, 70)
    }, 400)
  }

  stopHold() {
    clearTimeout(this.timer)
    clearInterval(this.interval)
    this.timer = null
    this.interval = null
  }

  disconnect() {
    this.stopHold()
  }
}
