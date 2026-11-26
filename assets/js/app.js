// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/zachary_site"
import topbar from "../vendor/topbar"

const THEME_COOKIE = "zd_theme"
const colorSchemeQuery = window.matchMedia("(prefers-color-scheme: dark)")

const resolveTheme = (pref) => {
  if (!pref || pref === "system") {
    return colorSchemeQuery.matches ? "dark" : "light"
  }
  return pref
}

const applyTheme = (pref) => {
  const safePref = pref || "system"
  document.documentElement.dataset.themePref = safePref
  document.documentElement.dataset.theme = resolveTheme(safePref)
}

window.ZDTheme = {
  resolve: resolveTheme,
  getPref() {
    return document.documentElement.dataset.themePref || "system"
  },
  set(pref) {
    const safePref = pref || "system"
    document.cookie = `${THEME_COOKIE}=${encodeURIComponent(safePref)}; path=/; max-age=31536000; SameSite=Lax`
    applyTheme(safePref)
    const menu = document.getElementById("theme-picker-menu")
    if (menu) menu.open = false
  },
}

colorSchemeQuery.addEventListener("change", () => {
  if (window.ZDTheme.getPref() === "system") {
    applyTheme("system")
  }
})

document.addEventListener("click", (event) => {
  const menu = document.getElementById("theme-picker-menu")
  if (menu && menu.open && !menu.contains(event.target)) {
    menu.open = false
  }
})

document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    const menu = document.getElementById("theme-picker-menu")
    if (menu && menu.open) menu.open = false
  }
})

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#15803D"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()
window.liveSocket = liveSocket

if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    reloader.enableServerLogs()

    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if (keyDown === "c") {
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if (keyDown === "d") {
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}
