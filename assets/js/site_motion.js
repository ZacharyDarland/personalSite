// Reactive UI enhancements for zacharydarland.com
// Zero dependencies, theme-aware, LiveView-safe, and prefers-reduced-motion compliant.

const reducedMotionQuery = window.matchMedia("(prefers-reduced-motion: reduce)")
const finePointerQuery = window.matchMedia("(any-hover: hover) and (any-pointer: fine)")

let revealObserver = null
let countObserver = null
let scrollRaf = null
let initialized = false

function isReducedMotion() {
  return reducedMotionQuery.matches
}

function isFinePointer() {
  return finePointerQuery.matches
}

// 1. Scroll progress bar, header scroll elevation, and timeline rail fill
function updateScrollReactive() {
  scrollRaf = null
  const doc = document.documentElement
  const scrollTop = window.scrollY || doc.scrollTop || 0
  const maxScroll = Math.max(1, doc.scrollHeight - window.innerHeight)
  const progress = Math.min(1, Math.max(0, scrollTop / maxScroll))
  doc.style.setProperty("--scroll-progress", progress.toFixed(4))

  const header = document.getElementById("site-header")
  if (header) {
    header.classList.toggle("is-scrolled", scrollTop > 12)
  }

  for (const timeline of document.querySelectorAll("[data-timeline]")) {
    const rect = timeline.getBoundingClientRect()
    const vh = window.innerHeight || 800
    const start = vh * 0.72
    const total = Math.max(1, rect.height)
    const filled = Math.min(1, Math.max(0.08, (start - rect.top) / total))
    timeline.style.setProperty("--timeline-progress", filled.toFixed(4))
  }
}

function scheduleScrollUpdate() {
  if (scrollRaf === null) {
    scrollRaf = requestAnimationFrame(updateScrollReactive)
  }
}

// 2. Pointer-tracking spotlight on cards + gentle 3D perspective tilt
function bindPointerEffects() {
  let activeTilt = null

  document.addEventListener(
    "pointermove",
    (e) => {
      if (e.pointerType === "touch" || !isFinePointer() || isReducedMotion()) return
      if (!(e.target instanceof Element)) return

      const card = e.target.closest(".site-card-interactive, .bento-card")
      if (card) {
        const rect = card.getBoundingClientRect()
        const x = ((e.clientX - rect.left) / Math.max(1, rect.width)) * 100
        const y = ((e.clientY - rect.top) / Math.max(1, rect.height)) * 100
        card.style.setProperty("--mx", `${x.toFixed(1)}%`)
        card.style.setProperty("--my", `${y.toFixed(1)}%`)
      }

      const tilt = e.target.closest("[data-tilt]")
      if (activeTilt && activeTilt !== tilt) {
        activeTilt.style.setProperty("--rx", "0deg")
        activeTilt.style.setProperty("--ry", "0deg")
        activeTilt = null
      }

      if (tilt) {
        const rect = tilt.getBoundingClientRect()
        const px = (e.clientX - rect.left) / Math.max(1, rect.width) - 0.5
        const py = (e.clientY - rect.top) / Math.max(1, rect.height) - 0.5
        const maxDeg = Number(tilt.dataset.tiltMax || 4)
        tilt.style.setProperty("--rx", `${(-py * maxDeg * 2).toFixed(2)}deg`)
        tilt.style.setProperty("--ry", `${(px * maxDeg * 2).toFixed(2)}deg`)
        activeTilt = tilt
      }
    },
    {passive: true},
  )

  document.addEventListener(
    "pointerleave",
    () => {
      if (activeTilt) {
        activeTilt.style.setProperty("--rx", "0deg")
        activeTilt.style.setProperty("--ry", "0deg")
        activeTilt = null
      }
    },
    {passive: true},
  )
}

// 3. Progressive scroll reveals (gracefully no-ops without JS or with reduced motion)
function scanReveals() {
  const items = document.querySelectorAll("[data-reveal]:not(.is-visible)")
  if (items.length === 0) return

  if (isReducedMotion() || typeof IntersectionObserver === "undefined") {
    for (const el of items) el.classList.add("is-visible")
    return
  }

  document.documentElement.classList.add("js-motion-ready")

  if (!revealObserver) {
    revealObserver = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible")
            revealObserver.unobserve(entry.target)
          }
        }
      },
      {threshold: 0.08, rootMargin: "0px 0px -30px 0px"},
    )
  }

  const vh = window.innerHeight || 900
  for (const el of items) {
    const rect = el.getBoundingClientRect()
    if (rect.top < vh * 0.96) {
      el.classList.add("is-visible")
    } else {
      revealObserver.observe(el)
    }
  }
}

// 4. Smooth count-up stats when scrolled into view
function animateCounter(el) {
  if (el.dataset.counted === "true") return
  el.dataset.counted = "true"

  const target = Number(el.dataset.countTo)
  const suffix = el.dataset.countSuffix || ""
  if (!Number.isFinite(target) || isReducedMotion()) {
    el.textContent = `${target}${suffix}`
    return
  }

  const duration = 680
  const startTime = performance.now()
  const step = (now) => {
    const t = Math.min(1, (now - startTime) / duration)
    const eased = 1 - Math.pow(1 - t, 3)
    const value = Math.round(eased * target)
    el.textContent = `${value}${suffix}`
    if (t < 1) {
      requestAnimationFrame(step)
    }
  }
  requestAnimationFrame(step)
}

function scanCounters() {
  const counters = document.querySelectorAll("[data-count-to]:not([data-counted='true'])")
  if (counters.length === 0) return

  if (isReducedMotion() || typeof IntersectionObserver === "undefined") {
    for (const el of counters) animateCounter(el)
    return
  }

  if (!countObserver) {
    countObserver = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            animateCounter(entry.target)
            countObserver.unobserve(entry.target)
          }
        }
      },
      {threshold: 0.25},
    )
  }

  for (const el of counters) countObserver.observe(el)
}

// 5. One-click copy with sparkle burst feedback
function spawnCopyBurst(btn) {
  if (isReducedMotion()) return
  const count = 10
  for (let i = 0; i < count; i += 1) {
    const spark = document.createElement("span")
    spark.className = "copy-burst-spark"
    const angle = (Math.PI * 2 * i) / count + (Math.random() - 0.5) * 0.35
    const dist = 24 + Math.random() * 26
    spark.style.setProperty("--sx", `${(Math.cos(angle) * dist).toFixed(1)}px`)
    spark.style.setProperty("--sy", `${(Math.sin(angle) * dist).toFixed(1)}px`)
    btn.appendChild(spark)
    spark.addEventListener("animationend", () => spark.remove(), {once: true})
    setTimeout(() => spark.remove(), 750)
  }
}

function bindCopyButtons() {
  document.addEventListener("click", async (e) => {
    if (!(e.target instanceof Element)) return
    const btn = e.target.closest("[data-copy-text]")
    if (!btn) return

    const value = btn.dataset.copyText
    if (!value) return

    const labelEl = btn.querySelector("[data-copy-label]") || btn
    const original = btn.dataset.copyOriginal || labelEl.textContent
    btn.dataset.copyOriginal = original

    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(value)
      }
      labelEl.textContent = btn.dataset.copySuccess || "Copied!"
      btn.dataset.copied = "true"
      spawnCopyBurst(btn)

      clearTimeout(Number(btn.dataset.copyTimer || 0))
      const timer = setTimeout(() => {
        labelEl.textContent = original
        delete btn.dataset.copied
      }, 2200)
      btn.dataset.copyTimer = String(timer)
    } catch {
      labelEl.textContent = value
    }
  })
}

// 6. Command Palette (⌘K / Ctrl+K / button click)
function getCommandPalette() {
  return document.getElementById("site-command-palette")
}

function getVisibleCmdItems(palette) {
  return Array.from(palette.querySelectorAll("[data-cmd-item]")).filter(
    (el) => !el.hidden,
  )
}

function setSelectedCmdIndex(palette, nextIndex) {
  const items = getVisibleCmdItems(palette)
  if (items.length === 0) return

  const clamped = ((nextIndex % items.length) + items.length) % items.length
  items.forEach((item, idx) => {
    item.setAttribute("aria-selected", idx === clamped ? "true" : "false")
    if (idx === clamped) {
      item.scrollIntoView({block: "nearest"})
    }
  })
  palette.dataset.selectedIndex = String(clamped)
}

function filterCmdPalette(palette, query) {
  const q = query.trim().toLowerCase()
  const items = palette.querySelectorAll("[data-cmd-item]")
  let visibleCount = 0

  for (const item of items) {
    const haystack = (item.dataset.cmdSearch || item.textContent || "").toLowerCase()
    const matched = q === "" || haystack.includes(q)
    item.hidden = !matched
    if (matched) visibleCount += 1
  }

  for (const group of palette.querySelectorAll("[data-cmd-group]")) {
    const hasVisible = Array.from(group.querySelectorAll("[data-cmd-item]")).some(
      (item) => !item.hidden,
    )
    group.hidden = !hasVisible
  }

  const emptyEl = palette.querySelector("[data-cmd-empty]")
  if (emptyEl) emptyEl.hidden = visibleCount > 0

  setSelectedCmdIndex(palette, 0)
}

let lastFocusedBeforeCmd = null

export function openCommandPalette() {
  const palette = getCommandPalette()
  if (!palette) return

  lastFocusedBeforeCmd = document.activeElement
  palette.hidden = false
  document.body.style.overflow = "hidden"

  const input = palette.querySelector("[data-cmd-input]")
  if (input) {
    input.value = ""
    filterCmdPalette(palette, "")
    requestAnimationFrame(() => input.focus())
  }
}

export function closeCommandPalette() {
  const palette = getCommandPalette()
  if (!palette || palette.hidden) return

  palette.hidden = true
  document.body.style.overflow = ""
  if (lastFocusedBeforeCmd && typeof lastFocusedBeforeCmd.focus === "function") {
    lastFocusedBeforeCmd.focus()
  }
  lastFocusedBeforeCmd = null
}

function bindCommandPalette() {
  document.addEventListener("click", (e) => {
    if (!(e.target instanceof Element)) return

    if (e.target.closest("[data-open-cmd]")) {
      e.preventDefault()
      openCommandPalette()
      return
    }

    if (e.target.closest("[data-close-cmd]")) {
      e.preventDefault()
      closeCommandPalette()
      return
    }

    const palette = getCommandPalette()
    if (!palette || palette.hidden) return

    if (e.target === palette) {
      closeCommandPalette()
      return
    }

    const themeBtn = e.target.closest("[data-cmd-theme]")
    if (themeBtn && palette.contains(themeBtn)) {
      const themeId = themeBtn.dataset.cmdTheme
      if (window.ZDTheme && themeId) {
        window.ZDTheme.set(themeId)
      }
      closeCommandPalette()
      return
    }

    const linkItem = e.target.closest("a[data-cmd-item]")
    if (linkItem && palette.contains(linkItem)) {
      closeCommandPalette()
    }
  })

  document.addEventListener("input", (e) => {
    if (!(e.target instanceof Element)) return
    const input = e.target.closest("[data-cmd-input]")
    if (!input) return
    const palette = getCommandPalette()
    if (palette) filterCmdPalette(palette, input.value)
  })

  document.addEventListener("keydown", (e) => {
    const palette = getCommandPalette()
    const isPaletteOpen = Boolean(palette && !palette.hidden)

    if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
      e.preventDefault()
      if (isPaletteOpen) {
        closeCommandPalette()
      } else {
        openCommandPalette()
      }
      return
    }

    if (!isPaletteOpen) return

    if (e.key === "Escape") {
      e.preventDefault()
      closeCommandPalette()
      return
    }

    const currentIdx = Number(palette.dataset.selectedIndex || 0)
    if (e.key === "ArrowDown") {
      e.preventDefault()
      setSelectedCmdIndex(palette, currentIdx + 1)
    } else if (e.key === "ArrowUp") {
      e.preventDefault()
      setSelectedCmdIndex(palette, currentIdx - 1)
    } else if (e.key === "Enter") {
      const items = getVisibleCmdItems(palette)
      const active = items[currentIdx]
      if (active) {
        e.preventDefault()
        active.click()
      }
    }
  })
}

// 7. Screenshot Lightbox for project detail pages
function bindLightbox() {
  document.addEventListener("click", (e) => {
    if (!(e.target instanceof Element)) return

    const trigger = e.target.closest("[data-lightbox-src]")
    if (trigger) {
      const modal = document.getElementById("project-lightbox")
      if (!modal) return
      const img = modal.querySelector("[data-lightbox-img]")
      const caption = modal.querySelector("[data-lightbox-caption]")
      if (img) {
        img.src = trigger.dataset.lightboxSrc || ""
        img.alt = trigger.dataset.lightboxAlt || ""
      }
      if (caption) {
        caption.textContent = trigger.dataset.lightboxCaption || ""
      }
      modal.hidden = false
      document.body.style.overflow = "hidden"
      return
    }

    const modal = document.getElementById("project-lightbox")
    if (!modal || modal.hidden) return

    if (e.target === modal || e.target.closest("[data-lightbox-close]")) {
      modal.hidden = true
      document.body.style.overflow = ""
    }
  })

  document.addEventListener("keydown", (e) => {
    if (e.key !== "Escape") return
    const modal = document.getElementById("project-lightbox")
    if (modal && !modal.hidden) {
      modal.hidden = true
      document.body.style.overflow = ""
    }
  })
}

// 8. Blog Article TOC builder
export function buildArticleToc(proseEl) {
  const tocHost = document.getElementById("article-toc-list")
  const tocCard = document.getElementById("article-toc-card")
  if (!proseEl || !tocHost || !tocCard) return

  const headings = Array.from(proseEl.querySelectorAll("h2[id], h3[id]"))
  if (headings.length < 2) {
    tocCard.hidden = true
    return
  }

  tocHost.innerHTML = ""
  for (const h of headings) {
    const li = document.createElement("li")
    if (h.tagName === "H3") li.className = "pl-3"

    const a = document.createElement("a")
    a.href = `#${h.id}`
    const clone = h.cloneNode(true)
    clone.querySelectorAll(".heading-anchor").forEach((n) => n.remove())
    a.textContent = clone.textContent.trim()
    a.className =
      "site-muted hover:site-accent-text block py-1 text-xs leading-snug transition-colors hover:underline underline-offset-4"
    li.appendChild(a)
    tocHost.appendChild(li)
  }

  tocCard.hidden = false
}

export function refreshSiteMotion() {
  scanReveals()
  scanCounters()
  updateScrollReactive()
  closeCommandPalette()
  const modal = document.getElementById("project-lightbox")
  if (modal && !modal.hidden) {
    modal.hidden = true
    document.body.style.overflow = ""
  }
}

export function initSiteMotion() {
  if (!initialized) {
    initialized = true
    bindPointerEffects()
    bindCopyButtons()
    bindCommandPalette()
    bindLightbox()
    window.addEventListener("scroll", scheduleScrollUpdate, {passive: true})
    window.addEventListener("resize", scheduleScrollUpdate, {passive: true})
  }
  refreshSiteMotion()
}
