import { Controller } from "@hotwired/stimulus"

// Closes the flash message by itself after 3 seconds
export default class extends Controller {
  connect() {
    setTimeout(() => {
      bootstrap.Alert.getOrCreateInstance(this.element).close()
    }, 3000)
  }
}
