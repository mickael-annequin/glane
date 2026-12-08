import { Controller } from "@hotwired/stimulus"
import flatpickr from "flatpickr"
import { French } from "flatpickr/dist/l10n/fr.js"

// Calendar for the booking collect date:
// the donor's closed days are greyed out and cannot be clicked.
// The Booking model still checks the date (collect_date_on_opening_day).
export default class extends Controller {
  static values = { openingDays: Array, maxDate: String }

  connect() {
    this.picker = flatpickr(this.element, {
      locale: French,
      dateFormat: "Y-m-d",      // value sent to Rails, e.g. 2026-12-24
      altInput: true,           // the user sees a nicer date...
      altFormat: "l j F Y",     // ...e.g. "jeudi 24 décembre 2026"
      minDate: "today",
      maxDate: this.maxDateValue || null,
      disable: [(date) => this.isClosed(date)],
      disableMobile: true       // otherwise phones show their own calendar, without the greyed days
    })
  }

  disconnect() {
    this.picker.destroy()
  }

  // getDay() counts like Ruby's Date#wday: 0 = Sunday, 1 = Monday...
  isClosed(date) {
    if (this.openingDaysValue.length === 0) return false // no opening days given: every day is allowed

    return !this.openingDaysValue.includes(date.getDay())
  }
}
