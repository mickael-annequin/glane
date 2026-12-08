import { Controller } from "@hotwired/stimulus"

// "Publier un don" form in several steps, one shown at a time.
// It is still one form, sent once with the "Publier" button at the last step.
// Without JavaScript every step stays visible.
export default class extends Controller {
  static targets = ["step", "field", "previous", "next", "submit", "counter", "bar"]

  connect() {
    // After a failed publish (422), open the first step that has an error:
    // a red field (.is-invalid) or a visible red message (.text-danger)
    const stepWithError = this.stepTargets.findIndex((step) => step.querySelector(".is-invalid, .text-danger:not(.d-none)"))
    this.index = stepWithError === -1 ? 0 : stepWithError
    this.showStep()
  }

  next() {
    // Check every required field of this step: each wrong one shows its red message
    const fields = this.fieldTargets.filter((field) => this.stepTargets[this.index].contains(field))
    const wrongFields = fields.filter((field) => !this.isValid(field))
    wrongFields.forEach((field) => this.toggleError(field, true))
    if (wrongFields.length > 0) return

    if (this.index < this.stepTargets.length - 1) {
      this.index += 1
      this.showStep()
    }
  }

  previous() {
    if (this.index > 0) {
      this.index -= 1
      this.showStep()
    }
  }

  // Called each time a field changes: hides its red message once it is correct
  clearError(event) {
    const field = this.fieldTargets.find((f) => f.contains(event.target))
    if (field && this.isValid(field)) this.toggleError(field, false)
  }

  // The same rules as the Post model.
  // input[name]: only the fields sent to Rails (flatpickr adds a visible date field without a name)
  isValid(field) {
    const inputs = [...field.querySelectorAll("input[name]")]
    const input = inputs[0]

    if (input.type === "radio") return inputs.some((radio) => radio.checked) // category
    if (input.type === "number") {                                            // quantity
      const number = Number(input.value)
      return input.value !== "" && Number.isInteger(number) && number >= Number(input.min) && number <= Number(input.max)
    }
    return input.value.trim() !== ""                                          // name, limit date
  }

  // No message when the server already shows one for this field (see posts/_step_error)
  toggleError(field, show) {
    const message = field.querySelector("[data-steps-error]")
    if (message) message.classList.toggle("d-none", !show)
  }

  showStep() {
    const total = this.stepTargets.length
    const isLast = this.index === total - 1

    // Only hidden with d-none: the values typed in the other steps are kept
    this.stepTargets.forEach((step, i) => step.classList.toggle("d-none", i !== this.index))
    this.previousTarget.classList.toggle("d-none", this.index === 0)
    this.nextTarget.classList.toggle("d-none", isLast)
    this.submitTarget.classList.toggle("d-none", !isLast)

    this.counterTarget.textContent = `Étape ${this.index + 1} sur ${total}`
    this.barTarget.style.width = `${((this.index + 1) / total) * 100}%`
  }
}
