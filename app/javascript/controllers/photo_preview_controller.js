import { Controller } from "@hotwired/stimulus"

// Shows the chosen photo inside the camera button, before the form is sent
export default class extends Controller {
  static targets = ["icon", "image"]

  show(event) {
    const file = event.target.files[0]
    if (!file) return

    // A temporary local URL: the photo is only uploaded when the form is sent
    this.imageTarget.src = URL.createObjectURL(file)
    this.imageTarget.classList.remove("d-none")
    this.iconTarget.classList.add("d-none")
  }
}
