// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/zachary_site"
import topbar from "../vendor/topbar"
import {buildArticleToc, initSiteMotion, refreshSiteMotion} from "./site_motion"

const THEME_COOKIE = "zd_theme"
const THEME_IDS = [
  "system",
  "light",
  "dark",
  "aquarium",
  "aurora",
  "corgi",
  "crt-amber",
  "forest",
  "heavy-metal",
  "monsoon",
  "orbital",
  "outrun",
  "red-rock",
  "retro-os",
  "tokyo-midnight",
  "volcano",
]
const SCENE_THEMES = new Set([
  "crt-amber",
  "corgi",
  "heavy-metal",
  "forest",
  "monsoon",
  "volcano",
  "aquarium",
  "aurora",
  "orbital",
  "outrun",
  "red-rock",
])

const colorSchemeQuery = window.matchMedia("(prefers-color-scheme: dark)")
const reducedMotionQuery = window.matchMedia("(prefers-reduced-motion: reduce)")
const sceneCache = new Map()
let corgiModulePromise = null
let activeSceneRequest = 0

const normalizeTheme = (pref) => {
  if (pref === "brutalist-metal") return "heavy-metal"
  if (pref === "packet-sniffer") return "system"
  return pref || "system"
}

const resolveTheme = (pref) => {
  const normalized = normalizeTheme(pref)
  if (normalized === "system") {
    return colorSchemeQuery.matches ? "dark" : "light"
  }
  return normalized
}

const syncThemeOptionState = (pref) => {
  const resolved = resolveTheme(pref)
  for (const btn of document.querySelectorAll("[data-theme-option]")) {
    const selected = btn.dataset.themeOption === pref
    btn.setAttribute("aria-pressed", selected ? "true" : "false")
  }
  for (const btn of document.querySelectorAll("[data-theme-quick]")) {
    const selected = btn.dataset.themeQuick === pref || btn.dataset.themeQuick === resolved
    btn.setAttribute("aria-pressed", selected ? "true" : "false")
  }
  const activeName = document.querySelector(`[data-theme-option="${pref}"]`)?.dataset.themeName
  for (const label of document.querySelectorAll("[data-active-theme-name]")) {
    if (activeName) label.textContent = activeName
  }
}

const syncTopbarColor = () => {
  const accent = getComputedStyle(document.documentElement).getPropertyValue("--accent").trim()
  if (accent) {
    topbar.config({barColors: {0: accent}, shadowColor: "rgba(0, 0, 0, .28)"})
  }
}

const maybeSyncCorgiPark = async () => {
  const isCorgi = document.documentElement.dataset.theme === "corgi"
  if (isCorgi) {
    corgiModulePromise ||= import("./corgi_park")
    const mod = await corgiModulePromise
    mod.syncCorgiPark()
  } else if (corgiModulePromise) {
    const mod = await corgiModulePromise
    mod.syncCorgiPark()
  }
}

const ensureThemeScene = async (resolved) => {
  const host = document.getElementById("theme-scene-host")
  if (!host) return

  const requestId = ++activeSceneRequest

  if (!SCENE_THEMES.has(resolved)) {
    host.innerHTML = ""
    host.dataset.loadedScene = ""
    await maybeSyncCorgiPark()
    return
  }

  if (host.dataset.loadedScene === resolved && host.children.length > 0) {
    sceneCache.set(resolved, host.innerHTML)
    await maybeSyncCorgiPark()
    return
  }

  let html = sceneCache.get(resolved)
  if (html === undefined) {
    try {
      const response = await fetch(`/theme-scene/${encodeURIComponent(resolved)}`, {
        headers: {Accept: "text/html"},
      })
      if (!response.ok) return
      html = await response.text()
      sceneCache.set(resolved, html)
    } catch {
      return
    }
  }

  if (requestId !== activeSceneRequest) return
  host.innerHTML = html
  host.dataset.loadedScene = resolved
  await maybeSyncCorgiPark()
}

const applyTheme = (pref) => {
  const safePref = normalizeTheme(pref)
  const resolved = resolveTheme(safePref)
  document.documentElement.dataset.themePref = safePref
  document.documentElement.dataset.theme = resolved
  syncThemeOptionState(safePref)
  syncTopbarColor()
  void ensureThemeScene(resolved)
}

window.ZDTheme = {
  resolve: resolveTheme,
  getPref() {
    return document.documentElement.dataset.themePref || "system"
  },
  set(pref) {
    const safePref = normalizeTheme(pref)
    document.cookie = `${THEME_COOKIE}=${encodeURIComponent(safePref)}; path=/; max-age=31536000; SameSite=Lax`
    applyTheme(safePref)
    const menu = document.getElementById("theme-picker-menu")
    if (menu) menu.open = false
  },
  next() {
    const current = this.getPref()
    const idx = THEME_IDS.indexOf(current)
    const nextId = THEME_IDS[(idx + 1) % THEME_IDS.length]
    this.set(nextId)
    return nextId
  },
  random() {
    const current = this.getPref()
    const pool = THEME_IDS.filter((id) => id !== current && id !== "system")
    const choice = pool[Math.floor(Math.random() * pool.length)] || "corgi"
    this.set(choice)
    return choice
  },
}

colorSchemeQuery.addEventListener("change", () => {
  if (window.ZDTheme.getPref() === "system") {
    applyTheme("system")
  }
})

reducedMotionQuery.addEventListener("change", () => {
  void maybeSyncCorgiPark()
})

const bootTheme = () => {
  const pref = window.ZDTheme.getPref()
  const resolved = document.documentElement.dataset.theme || resolveTheme(pref)
  syncThemeOptionState(pref)
  syncTopbarColor()
  void ensureThemeScene(resolved)
  initSiteMotion()
}

document.addEventListener("DOMContentLoaded", bootTheme)
if (document.readyState !== "loading") bootTheme()

document.addEventListener("click", (event) => {
  const menu = document.getElementById("theme-picker-menu")
  if (menu && menu.open && !menu.contains(event.target)) {
    menu.open = false
  }

  if (!(event.target instanceof Element)) return

  const quickBtn = event.target.closest("[data-theme-quick]")
  if (quickBtn) {
    const targetTheme = quickBtn.dataset.themeQuick
    if (targetTheme) window.ZDTheme.set(targetTheme)
    return
  }

  const actionBtn = event.target.closest("[data-theme-action]")
  if (actionBtn) {
    const action = actionBtn.dataset.themeAction
    if (action === "next") window.ZDTheme.next()
    if (action === "random") window.ZDTheme.random()
  }
})

document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    const menu = document.getElementById("theme-picker-menu")
    if (menu && menu.open) {
      menu.open = false
      menu.querySelector("summary")?.focus()
    }
  }
})

const enhanceCodeBlocks = (root) => {
  if (!root || !navigator.clipboard) return

  for (const pre of root.querySelectorAll("pre")) {
    if (pre.querySelector(".code-copy-btn")) continue

    const codeEl = pre.querySelector("code") || pre
    const btn = document.createElement("button")
    btn.type = "button"
    btn.className = "code-copy-btn"
    btn.textContent = "Copy"
    btn.setAttribute("aria-label", "Copy code to clipboard")

    let resetTimer = null
    btn.addEventListener("click", async () => {
      try {
        await navigator.clipboard.writeText(codeEl.innerText.replace(/\n$/, ""))
        btn.textContent = "Copied"
        btn.dataset.copied = "true"
        clearTimeout(resetTimer)
        resetTimer = setTimeout(() => {
          btn.textContent = "Copy"
          delete btn.dataset.copied
        }, 1800)
      } catch {
        btn.textContent = "Failed"
        clearTimeout(resetTimer)
        resetTimer = setTimeout(() => {
          btn.textContent = "Copy"
        }, 1800)
      }
    })

    pre.appendChild(btn)
  }
}

const Hooks = {
  ...colocatedHooks,
  ArticleEnhancements: {
    mounted() {
      enhanceCodeBlocks(this.el)
      buildArticleToc(this.el)
    },
    updated() {
      enhanceCodeBlocks(this.el)
      buildArticleToc(this.el)
    },
  },
  ThemeQuickSync: {
    mounted() {
      syncThemeOptionState(window.ZDTheme.getPref())
    },
    updated() {
      syncThemeOptionState(window.ZDTheme.getPref())
    },
  },
}

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: Hooks,
  dom: {
    onBeforeElUpdated(from, to) {
      if (from.hasAttribute("data-reveal") && from.classList.contains("is-visible")) {
        to.classList.add("is-visible")
      }
      if (from.dataset.counted === "true") {
        to.dataset.counted = "true"
      }
      if (from.hasAttribute("data-theme-quick") || from.hasAttribute("data-theme-option")) {
        to.setAttribute("aria-pressed", from.getAttribute("aria-pressed") || "false")
      }
    },
  },
})

// Show progress bar on live navigation and form submits
syncTopbarColor()
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// Sync theme button aria-pressed and reactive motion across LiveView page navigations
window.addEventListener("phx:page-loading-stop", () => {
  syncThemeOptionState(window.ZDTheme.getPref())
  syncTopbarColor()
  refreshSiteMotion()
})

// connect if there are any LiveViews on the page
liveSocket.connect()
window.liveSocket = liveSocket

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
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
