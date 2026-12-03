defmodule ZacharySiteWeb.ThemeScene do
  @moduledoc """
  Pure CSS + inline SVG ambient background scenes rendered outside the LiveView
  container so animations never flicker or reset across LiveView navigations.
  """
  use Phoenix.Component

  def backdrop(assigns) do
    ~H"""
    <div
      class="theme-scenes-root pointer-events-none fixed inset-0 z-0 overflow-hidden"
      aria-hidden="true"
    >
      <%!-- CRT Amber scanlines & vignette --%>
      <div class="theme-scene scene-crt-amber">
        <div class="crt-scanlines" />
        <div class="crt-vignette" />
      </div>

      <%!-- Corgi Time: paw pattern + wandering red sable corgi, white-head corgi & white chihuahua --%>
      <div class="theme-scene scene-corgi">
        <div class="corgi-paws" />
        <div class="corgi-playground">
          <%!-- Cozy Dog Bed (pops in occasionally for naps) --%>
          <div class="park-prop corgi-dog-bed" data-park-prop="bed">
            <svg viewBox="0 0 112 76" class="w-[112px] h-[76px] drop-shadow-sm">
              <%!-- Soft ground shadow --%>
              <ellipse cx="56" cy="59" rx="50" ry="12" fill="#451a03" opacity="0.16" />
              <%!-- Outer bolstered bolster rim --%>
              <ellipse
                cx="56"
                cy="44"
                rx="49"
                ry="23"
                fill="#b45309"
                stroke="#78350f"
                stroke-width="2"
              />
              <ellipse cx="56" cy="40" rx="46" ry="20" fill="#d97706" />
              <%!-- Cozy plush cream cushion --%>
              <ellipse
                cx="56"
                cy="42"
                rx="35"
                ry="14"
                fill="#fef3c7"
                stroke="#f59e0b"
                stroke-width="1.4"
              />
              <%!-- Subtle stitched paw emblem on front bolster --%>
              <circle cx="56" cy="59" r="3" fill="#fde68a" opacity="0.85" />
              <circle cx="51" cy="56" r="1.4" fill="#fde68a" opacity="0.85" />
              <circle cx="56" cy="54.5" r="1.4" fill="#fde68a" opacity="0.85" />
              <circle cx="61" cy="56" r="1.4" fill="#fde68a" opacity="0.85" />
            </svg>
          </div>

          <%!-- Shared Water Dish (girls take turns drinking) --%>
          <div class="park-prop corgi-water-dish" data-park-prop="water-dish">
            <svg viewBox="0 0 68 44" class="w-[68px] h-[44px] drop-shadow-sm">
              <ellipse cx="34" cy="36" rx="29" ry="7" fill="#1e293b" opacity="0.16" />
              <path
                d="M10,20 L14,33 Q34,39 54,33 L58,20 Z"
                fill="#0284c7"
                stroke="#075985"
                stroke-width="1.6"
              />
              <ellipse
                cx="34"
                cy="19"
                rx="24"
                ry="10"
                fill="#38bdf8"
                stroke="#075985"
                stroke-width="1.6"
              />
              <ellipse cx="34" cy="20" rx="19" ry="7.2" fill="#7dd3fc" />
              <ellipse cx="27" cy="18.5" rx="7" ry="2.2" fill="#e0f2fe" opacity="0.75" />
              <ellipse
                class="water-ripple"
                cx="34"
                cy="20"
                rx="13"
                ry="4.5"
                fill="none"
                stroke="#f0f9ff"
                stroke-width="1.2"
              />
            </svg>
          </div>

          <%!-- Three Food Bowls (Princess, Willow & Pepita eat together at mealtime) --%>
          <%= for {idx, rim, body, stroke} <- [
                {0, "#fb7185", "#e11d48", "#881337"},
                {1, "#2dd4bf", "#0d9488", "#115e59"},
                {2, "#fbbf24", "#d97706", "#78350f"}
              ] do %>
            <div class="park-prop corgi-food-bowl" data-park-prop={"food-bowl-#{idx}"}>
              <svg viewBox="0 0 74 48" class="w-[74px] h-[48px] drop-shadow-sm">
                <ellipse cx="37" cy="39" rx="31" ry="7.5" fill="#1e1b18" opacity="0.18" />
                <path
                  d="M9,22 L14,36 Q37,42 60,36 L65,22 Z"
                  fill={body}
                  stroke={stroke}
                  stroke-width="1.6"
                />
                <ellipse
                  cx="37"
                  cy="21"
                  rx="28"
                  ry="11"
                  fill={rim}
                  stroke={stroke}
                  stroke-width="1.6"
                />
                <ellipse cx="37" cy="21" rx="22" ry="7.8" fill="#fef3c7" opacity="0.92" />

                <%!-- 1. T-Bone Steak --%>
                <g class="bowl-food" data-food-item="steak">
                  <path
                    d="M21,21 Q22,14 34,14 Q48,14 52,19 Q54,24 44,26 Q30,27 22,24 Z"
                    fill="#7f1d1d"
                    stroke="#450a0a"
                    stroke-width="1.1"
                  />
                  <path
                    d="M24,21 Q26,16 35,16 Q45,16 48,20 Q45,24 34,24 Z"
                    fill="#b91c1c"
                  />
                  <path
                    d="M35,15 L35,25 M31,17 L41,17"
                    stroke="#fef2f2"
                    stroke-width="2.1"
                    stroke-linecap="round"
                  />
                  <path
                    d="M27,18 L29,22 M42,18 L44,22"
                    stroke="#450a0a"
                    stroke-width="1"
                    opacity="0.65"
                  />
                </g>

                <%!-- 2. Roasted Chicken --%>
                <g class="bowl-food" data-food-item="chicken">
                  <ellipse
                    cx="36"
                    cy="20.5"
                    rx="13.5"
                    ry="6.8"
                    fill="#b45309"
                    stroke="#78350f"
                    stroke-width="1.1"
                  />
                  <ellipse cx="34" cy="18.8" rx="9" ry="3.5" fill="#d97706" />
                  <rect
                    x="46"
                    y="18.2"
                    width="8"
                    height="3.2"
                    rx="1.4"
                    fill="#fef3c7"
                    stroke="#78350f"
                    stroke-width="0.9"
                  />
                  <circle cx="54" cy="18.3" r="1.8" fill="#fef3c7" />
                  <circle cx="54" cy="21" r="1.8" fill="#fef3c7" />
                  <ellipse cx="32" cy="17.5" rx="4" ry="1.4" fill="#fde68a" opacity="0.65" />
                </g>

                <%!-- 3. Baked Whole Fish --%>
                <g class="bowl-food" data-food-item="fish">
                  <path
                    d="M47,20.5 L55,15 L53,20.5 L55,26 Z"
                    fill="#60a5fa"
                    stroke="#1e3a8a"
                    stroke-width="1"
                  />
                  <ellipse
                    cx="35"
                    cy="20.5"
                    rx="14"
                    ry="6.2"
                    fill="#93c5fd"
                    stroke="#1e3a8a"
                    stroke-width="1.1"
                  />
                  <ellipse cx="35" cy="19.2" rx="10" ry="2.6" fill="#dbeafe" opacity="0.7" />
                  <circle cx="26.5" cy="19.3" r="1.5" fill="#1e293b" />
                  <path
                    d="M32,17 L34,23 M37,17 L39,23 M42,17.5 L44,22.5"
                    stroke="#1d4ed8"
                    stroke-width="1"
                    opacity="0.55"
                  />
                </g>

                <%!-- 4. Glazed Ham --%>
                <g class="bowl-food" data-food-item="ham">
                  <ellipse
                    cx="37"
                    cy="20.5"
                    rx="14.5"
                    ry="6.6"
                    fill="#f43f5e"
                    stroke="#881337"
                    stroke-width="1.1"
                  />
                  <ellipse cx="37" cy="19.5" rx="11.5" ry="4.4" fill="#fb7185" />
                  <circle cx="34" cy="20" r="2.6" fill="#fef3c7" stroke="#881337" stroke-width="0.9" />
                  <path
                    d="M41,17 L45,22 M43,22 L47,17"
                    stroke="#ffe4e6"
                    stroke-width="1"
                    opacity="0.75"
                  />
                </g>
              </svg>
            </div>
          <% end %>

          <%!-- 1. Red Sable Corgi: Princess (~30% bigger) --%>
          <div
            class="wander-dog dog-red-sable"
            data-wander-dog
            data-dog-id="red-sable"
            data-dog-kind="corgi"
          >
            <div class="dog-speech" data-dog-speech></div>
            <div class="wander-dog-flip">
              <div class="wander-dog-bob">
                <svg viewBox="0 0 96 64" class="w-[104px] h-[73px] drop-shadow-sm">
                  <%!-- Back legs --%>
                  <g class="dog-leg dog-leg-b">
                    <rect x="23" y="42" width="7" height="14" rx="3.5" fill="#9a4419" />
                    <ellipse cx="27" cy="56" rx="4.5" ry="2.5" fill="#fffbf5" />
                    <rect x="52" y="42" width="7" height="14" rx="3.5" fill="#9a4419" />
                    <ellipse cx="56" cy="56" rx="4.5" ry="2.5" fill="#fffbf5" />
                  </g>
                  <%!-- Nubby tail --%>
                  <ellipse cx="14" cy="34" rx="6" ry="5" fill="#c86d2d" class="dog-tail" />
                  <%!-- Fluffy corgi body + sable saddle --%>
                  <rect x="16" y="25" width="48" height="22" rx="11" fill="#c86d2d" />
                  <path d="M22,26 Q40,22 56,28 Q42,36 22,33 Z" fill="#8c3e18" />
                  <%!-- White chest ruff & belly --%>
                  <ellipse cx="60" cy="38" rx="8" ry="9" fill="#fffbf5" />
                  <path d="M24,44 Q40,48 56,44 L56,47 Q40,49 24,47 Z" fill="#fffbf5" />
                  <%!-- Front legs --%>
                  <g class="dog-leg dog-leg-a">
                    <rect x="28" y="42" width="7" height="15" rx="3.5" fill="#c86d2d" />
                    <ellipse cx="32" cy="57" rx="4.5" ry="2.5" fill="#fffbf5" />
                    <rect x="57" y="42" width="7" height="15" rx="3.5" fill="#c86d2d" />
                    <ellipse cx="61" cy="57" rx="4.5" ry="2.5" fill="#fffbf5" />
                  </g>
                  <%!-- Head & perky ears --%>
                  <path d="M55,19 L50,4 L63,13 Z" fill="#8c3e18" />
                  <path d="M56,17 L52.5,7 L61,13 Z" fill="#f9a8d4" opacity="0.7" />
                  <path d="M68,18 L75,3 L78,19 Z" fill="#8c3e18" />
                  <path d="M70,17 L74,7 L76,17 Z" fill="#f9a8d4" opacity="0.7" />
                  <circle cx="67" cy="24" r="13" fill="#c86d2d" />
                  <%!-- White blaze & muzzle --%>
                  <path
                    d="M66,13 Q68,20 65,24 L75,24 Q79,27 77,33 Q70,37 62,33 Q60,27 65,24 Z"
                    fill="#fffbf5"
                  />
                  <circle cx="65" cy="22" r="2" fill="#1e1b18" />
                  <circle cx="74" cy="22" r="2" fill="#1e1b18" />
                  <circle cx="65.7" cy="21.2" r="0.6" fill="#ffffff" />
                  <circle cx="74.7" cy="21.2" r="0.6" fill="#ffffff" />
                  <ellipse cx="75.5" cy="27.5" rx="2.8" ry="2" fill="#1e1b18" />
                  <path
                    d="M72,30 Q74.5,33 77,30"
                    fill="none"
                    stroke="#3b2314"
                    stroke-width="1.3"
                    stroke-linecap="round"
                  />
                </svg>
              </div>
            </div>
          </div>

          <%!-- 2. Red Sable Corgi with White Head (~30% bigger) --%>
          <div
            class="wander-dog dog-white-head"
            data-wander-dog
            data-dog-id="white-head"
            data-dog-kind="corgi"
          >
            <div class="dog-speech" data-dog-speech></div>
            <div class="wander-dog-flip">
              <div class="wander-dog-bob">
                <svg viewBox="0 0 96 64" class="w-[104px] h-[73px] drop-shadow-sm">
                  <%!-- Back legs --%>
                  <g class="dog-leg dog-leg-b">
                    <rect x="23" y="42" width="7" height="14" rx="3.5" fill="#9a4419" />
                    <ellipse cx="27" cy="56" rx="4.5" ry="2.5" fill="#fffbf5" />
                    <rect x="52" y="42" width="7" height="14" rx="3.5" fill="#9a4419" />
                    <ellipse cx="56" cy="56" rx="4.5" ry="2.5" fill="#fffbf5" />
                  </g>
                  <%!-- Short nubby tail (same width as Princess's, ~1/3 the length) --%>
                  <ellipse cx="16.5" cy="34" rx="3" ry="5" fill="#c86d2d" class="dog-tail" />
                  <%!-- Red-sable corgi body --%>
                  <rect x="16" y="25" width="48" height="22" rx="11" fill="#c86d2d" />
                  <path d="M22,26 Q40,22 56,28 Q42,36 22,33 Z" fill="#8c3e18" />
                  <%!-- White collar & chest ruff --%>
                  <ellipse cx="60" cy="36" rx="9" ry="10" fill="#fffbf5" />
                  <path d="M24,44 Q40,48 56,44 L56,47 Q40,49 24,47 Z" fill="#fffbf5" />
                  <%!-- Front legs --%>
                  <g class="dog-leg dog-leg-a">
                    <rect x="28" y="42" width="7" height="15" rx="3.5" fill="#c86d2d" />
                    <ellipse cx="32" cy="57" rx="4.5" ry="2.5" fill="#fffbf5" />
                    <rect x="57" y="42" width="7" height="15" rx="3.5" fill="#fffbf5" />
                    <ellipse cx="61" cy="57" rx="4.5" ry="2.5" fill="#fffbf5" />
                  </g>
                  <%!-- Distinctly WHITE head with red-sable ear tips --%>
                  <path d="M55,19 L50,4 L63,13 Z" fill="#c86d2d" />
                  <path d="M56,17 L52.5,7 L61,13 Z" fill="#f9a8d4" opacity="0.7" />
                  <path d="M68,18 L75,3 L78,19 Z" fill="#c86d2d" />
                  <path d="M70,17 L74,7 L76,17 Z" fill="#f9a8d4" opacity="0.7" />
                  <circle cx="67" cy="24" r="13.5" fill="#fffbf5" stroke="#e2d4c0" stroke-width="1" />
                  <circle cx="65" cy="22" r="2.1" fill="#1e1b18" />
                  <circle cx="74" cy="22" r="2.1" fill="#1e1b18" />
                  <circle cx="65.7" cy="21.2" r="0.65" fill="#ffffff" />
                  <circle cx="74.7" cy="21.2" r="0.65" fill="#ffffff" />
                  <ellipse cx="76" cy="27.5" rx="2.7" ry="1.9" fill="#1e1b18" />
                  <path
                    d="M72,30 Q74.5,33 77,30"
                    fill="none"
                    stroke="#3b2314"
                    stroke-width="1.3"
                    stroke-linecap="round"
                  />
                </svg>
              </div>
            </div>
          </div>

          <%!-- 3. Smaller White Chihuahua (~30% bigger) --%>
          <div
            class="wander-dog dog-chihuahua"
            data-wander-dog
            data-dog-id="chihuahua"
            data-dog-kind="chihuahua"
          >
            <div class="dog-speech" data-dog-speech></div>
            <div class="wander-dog-flip">
              <div class="wander-dog-bob">
                <svg viewBox="0 0 80 60" class="w-[73px] h-[57px] drop-shadow-sm">
                  <%!-- Back dainty legs --%>
                  <g class="dog-leg dog-leg-b">
                    <rect
                      x="24"
                      y="39"
                      width="4.5"
                      height="14"
                      rx="2.2"
                      fill="#f3ece1"
                      stroke="#c4b5a3"
                      stroke-width="0.8"
                    />
                    <rect
                      x="44"
                      y="39"
                      width="4.5"
                      height="14"
                      rx="2.2"
                      fill="#f3ece1"
                      stroke="#c4b5a3"
                      stroke-width="0.8"
                    />
                  </g>
                  <%!-- Perky curled tail --%>
                  <path
                    d="M20,31 Q10,20 17,15"
                    fill="none"
                    stroke="#ffffff"
                    stroke-width="4.5"
                    stroke-linecap="round"
                  />
                  <path
                    d="M20,31 Q10,20 17,15"
                    fill="none"
                    stroke="#c4b5a3"
                    stroke-width="1"
                    stroke-linecap="round"
                  />
                  <%!-- Small slender body --%>
                  <rect
                    x="20"
                    y="27"
                    width="32"
                    height="15"
                    rx="7.5"
                    fill="#ffffff"
                    stroke="#c4b5a3"
                    stroke-width="1"
                  />
                  <%!-- Front dainty legs --%>
                  <g class="dog-leg dog-leg-a">
                    <rect
                      x="27"
                      y="40"
                      width="4.5"
                      height="14"
                      rx="2.2"
                      fill="#ffffff"
                      stroke="#c4b5a3"
                      stroke-width="0.8"
                    />
                    <rect
                      x="46"
                      y="40"
                      width="4.5"
                      height="14"
                      rx="2.2"
                      fill="#ffffff"
                      stroke="#c4b5a3"
                      stroke-width="0.8"
                    />
                  </g>
                  <%!-- Iconic huge pointy Chihuahua ears + round apple head --%>
                  <path d="M44,19 L36,2 L52,13 Z" fill="#ffffff" stroke="#c4b5a3" stroke-width="1" />
                  <path d="M44,17 L39,6 L50,14 Z" fill="#fbcfe8" />
                  <path d="M56,18 L66,2 L64,20 Z" fill="#ffffff" stroke="#c4b5a3" stroke-width="1" />
                  <path d="M57,17 L63,6 L62,17 Z" fill="#fbcfe8" />
                  <circle cx="53" cy="24" r="10.5" fill="#ffffff" stroke="#c4b5a3" stroke-width="1" />
                  <ellipse
                    cx="62"
                    cy="26.5"
                    rx="5"
                    ry="4"
                    fill="#ffffff"
                    stroke="#c4b5a3"
                    stroke-width="0.9"
                  />
                  <circle cx="51.5" cy="22.5" r="2.2" fill="#1e1b18" />
                  <circle cx="59" cy="22.5" r="2.2" fill="#1e1b18" />
                  <circle cx="52.2" cy="21.7" r="0.7" fill="#ffffff" />
                  <circle cx="59.7" cy="21.7" r="0.7" fill="#ffffff" />
                  <circle cx="65.5" cy="26" r="1.8" fill="#1e1b18" />
                </svg>
              </div>
            </div>
          </div>

          <%!-- Park Prop 1: Bouncing Tennis Ball --%>
          <div class="park-prop corgi-tennis-ball" data-park-prop="ball">
            <svg viewBox="0 0 28 28" class="w-7 h-7 drop-shadow-sm ball-spin">
              <circle cx="14" cy="14" r="12" fill="#d9f941" stroke="#65a30d" stroke-width="1.5" />
              <path
                d="M5,7 Q13,14 5,21 M23,7 Q15,14 23,21"
                fill="none"
                stroke="#ffffff"
                stroke-width="2"
                stroke-linecap="round"
              />
            </svg>
          </div>

          <%!-- Park Prop 2: Smooth Gliding Frisbee (no bounce) --%>
          <div class="park-prop corgi-frisbee" data-park-prop="frisbee">
            <svg viewBox="0 0 48 20" class="w-12 h-5 drop-shadow-sm frisbee-spin">
              <ellipse
                cx="24"
                cy="11"
                rx="22"
                ry="7"
                fill="#ef4444"
                stroke="#991b1b"
                stroke-width="1.4"
              />
              <ellipse cx="24" cy="9.5" rx="16" ry="4.5" fill="#f87171" />
              <ellipse cx="24" cy="9" rx="9" ry="2.3" fill="#fca5a5" opacity="0.85" />
            </svg>
          </div>

          <%!-- Park Prop 3: Uncatchable Cottontail Rabbit --%>
          <div class="park-prop corgi-rabbit" data-park-prop="rabbit">
            <div class="prop-flip">
              <svg viewBox="0 0 64 48" class="w-16 h-12 drop-shadow-sm rabbit-hop">
                <%!-- Fluffy white cottontail --%>
                <circle cx="13" cy="28" r="5" fill="#ffffff" stroke="#a8a29e" stroke-width="1" />
                <%!-- Hind & front hopping legs --%>
                <ellipse cx="23" cy="39" rx="6" ry="3.5" fill="#9ca3af" />
                <ellipse cx="44" cy="39" rx="5" ry="3" fill="#b4aca3" />
                <%!-- Bunny body --%>
                <ellipse
                  cx="29"
                  cy="29"
                  rx="13"
                  ry="10"
                  fill="#a8a29e"
                  stroke="#78716c"
                  stroke-width="1"
                />
                <%!-- Long ears --%>
                <ellipse
                  cx="38"
                  cy="10"
                  rx="3.2"
                  ry="9"
                  transform="rotate(-14 38 10)"
                  fill="#a8a29e"
                  stroke="#78716c"
                  stroke-width="1"
                />
                <ellipse cx="38" cy="10" rx="1.6" ry="6" transform="rotate(-14 38 10)" fill="#fbcfe8" />
                <ellipse
                  cx="45"
                  cy="10"
                  rx="3.2"
                  ry="9"
                  transform="rotate(8 45 10)"
                  fill="#a8a29e"
                  stroke="#78716c"
                  stroke-width="1"
                />
                <ellipse cx="45" cy="10" rx="1.6" ry="6" transform="rotate(8 45 10)" fill="#fbcfe8" />
                <%!-- Head, eye & pink nose --%>
                <circle cx="44" cy="22" r="8.5" fill="#b4aca3" stroke="#78716c" stroke-width="1" />
                <circle cx="47" cy="20.5" r="1.8" fill="#1e1b18" />
                <circle cx="47.5" cy="20" r="0.55" fill="#ffffff" />
                <circle cx="52" cy="23" r="1.7" fill="#f472b6" />
              </svg>
            </div>
          </div>

          <%!-- Dropped treats layer --%>
          <div class="corgi-treats-layer" data-treats-layer />

          <%!-- Floating petting hearts layer --%>
          <div class="corgi-hearts-layer" data-hearts-layer />
        </div>
      </div>

      <%!-- Heavy Metal: Metalocalypse-inspired Mordhaus fortress, searchlights, lightning & pyro --%>
      <div class="theme-scene scene-heavy-metal">
        <div class="metal-storm-glow" />
        <div class="metal-searchlight metal-searchlight-left" />
        <div class="metal-searchlight metal-searchlight-right" />
        <div class="metal-pyro metal-pyro-left" />
        <div class="metal-pyro metal-pyro-right" />
        <svg class="metal-lightning" viewBox="0 0 1440 500" preserveAspectRatio="none">
          <path
            d="M1110,0 L1068,118 L1122,126 L1052,258 L1094,264 L1026,395"
            fill="none"
            stroke="#fecaca"
            stroke-width="3.5"
            stroke-linecap="round"
            stroke-linejoin="round"
          />
          <path
            d="M270,0 L304,96 L262,108 L314,220"
            fill="none"
            stroke="#fca5a5"
            stroke-width="2.5"
            stroke-linecap="round"
            stroke-linejoin="round"
          />
        </svg>
        <svg class="metal-fortress" viewBox="0 0 1440 640" preserveAspectRatio="xMidYMax slice">
          <defs>
            <radialGradient id="metalInferno" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stop-color="#ef4444" stop-opacity="0.55" />
              <stop offset="50%" stop-color="#991b1b" stop-opacity="0.22" />
              <stop offset="100%" stop-color="#08080a" stop-opacity="0" />
            </radialGradient>
          </defs>
          <ellipse cx="220" cy="490" rx="220" ry="120" fill="url(#metalInferno)" />
          <ellipse cx="1220" cy="480" rx="240" ry="130" fill="url(#metalInferno)" />

          <%!-- Distant jagged black metal mountain crags --%>
          <path
            fill="#0d0d11"
            d="M0,640 L0,430 L110,275 L225,405 L350,245 L475,450 L620,495 L790,465 L950,295 L1085,410 L1215,215 L1345,380 L1440,305 L1440,640 Z"
          />

          <%!-- LEFT: Gothic-Industrial Mordhaus West Wing, Spiked Keep & Smokestacks --%>
          <g fill="#050507">
            <%!-- Twin smokestacks --%>
            <rect x="48" y="195" width="22" height="235" />
            <rect x="86" y="218" width="20" height="212" />
            <rect x="44" y="190" width="30" height="8" />
            <rect x="82" y="213" width="28" height="8" />
            <%!-- Main West Fortress + Gothic Spires --%>
            <rect x="115" y="245" width="165" height="395" />
            <polygon points="105,250 148,108 190,250" />
            <polygon points="196,250 240,126 284,250" />
            <rect x="145" y="88" width="6" height="35" />
            <rect x="237" y="108" width="6" height="32" />
            <%!-- Steel buttress wing & battlements --%>
            <rect x="280" y="355" width="105" height="285" />
            <polygon points="280,355 294,322 308,355 322,322 336,355 350,322 364,355 378,322 385,355" />
            <rect x="0" y="425" width="140" height="215" />
          </g>
          <%!-- Blood-red lancet windows on West Wing --%>
          <g class="metal-windows" fill="#dc2626">
            <path d="M148,285 Q156,265 164,285 V338 H148 Z" />
            <path d="M188,285 Q196,265 204,285 V338 H188 Z" />
            <path d="M228,285 Q236,265 244,285 V338 H228 Z" />
            <rect x="306" y="390" width="14" height="36" />
            <rect x="338" y="390" width="14" height="36" />
            <rect x="46" y="465" width="44" height="16" />
          </g>

          <%!-- RIGHT: Towering Mordhaus Citadel Spire, Iron Gantry & Skull-Peak Silos --%>
          <g fill="#050507">
            <%!-- High spire & lightning rods --%>
            <rect x="1175" y="190" width="195" height="450" />
            <polygon points="1165,195 1230,42 1295,195" />
            <polygon points="1285,205 1335,88 1385,205" />
            <rect x="1227" y="18" width="6" height="40" />
            <%!-- Industrial stacks & steel pipes --%>
            <rect x="1378" y="165" width="24" height="295" />
            <rect x="1410" y="188" width="22" height="272" />
            <rect x="1068" y="330" width="112" height="310" />
            <polygon points="1068,330 1084,292 1100,330 1116,292 1132,330 1148,292 1164,330 1180,292 1180,330" />
            <%!-- Iron truss bridge jutting toward center --%>
            <rect x="990" y="458" width="120" height="14" />
            <rect x="1005" y="472" width="10" height="168" />
          </g>
          <%!-- Glowing crimson cathedral slits & furnace vents --%>
          <g class="metal-windows" fill="#dc2626">
            <path d="M1210,238 Q1222,208 1234,238 V310 H1210 Z" />
            <path d="M1258,238 Q1270,208 1282,238 V310 H1258 Z" />
            <path d="M1314,250 Q1324,225 1334,250 V310 H1314 Z" />
            <rect x="1094" y="368" width="16" height="44" />
            <rect x="1128" y="368" width="16" height="44" />
            <rect x="1206" y="368" width="84" height="10" />
            <rect x="1206" y="392" width="84" height="10" />
          </g>
          <%!-- Rising industrial smoke plumes --%>
          <g fill="#18181b" opacity="0.55" class="metal-smoke">
            <circle cx="59" cy="160" r="22" />
            <circle cx="78" cy="126" r="28" />
            <circle cx="1390" cy="132" r="24" />
            <circle cx="1412" cy="95" r="32" />
          </g>
          <rect x="0" y="600" width="1440" height="40" fill="#030304" />
        </svg>
      </div>

      <%!-- Forest: layered pine silhouettes + fireflies --%>
      <div class="theme-scene scene-forest">
        <div class="forest-mist" />
        <svg class="forest-trees forest-trees-back" viewBox="0 0 1440 320" preserveAspectRatio="none">
          <path
            fill="#0d231a"
            d="M0,320 L0,210 L45,140 L90,210 L135,115 L185,205 L230,130 L280,220 L330,100 L385,210 L435,140 L485,215 L540,95 L595,210 L650,135 L700,215 L760,105 L820,210 L875,140 L930,220 L985,90 L1045,215 L1100,130 L1155,210 L1215,105 L1275,215 L1335,135 L1390,210 L1440,150 L1440,320 Z"
          />
        </svg>
        <svg class="forest-trees forest-trees-front" viewBox="0 0 1440 320" preserveAspectRatio="none">
          <path
            fill="#07140e"
            d="M0,320 L0,240 L60,160 L120,245 L175,140 L235,245 L290,170 L355,250 L415,125 L480,245 L545,165 L610,250 L670,135 L735,245 L795,160 L860,250 L920,120 L985,245 L1050,165 L1115,245 L1175,135 L1245,250 L1310,160 L1375,245 L1440,175 L1440,320 Z"
          />
        </svg>
        <span class="firefly f1" />
        <span class="firefly f2" />
        <span class="firefly f3" />
        <span class="firefly f4" />
        <span class="firefly f5" />
        <span class="firefly f6" />
        <span class="firefly f7" />
        <span class="firefly f8" />
      </div>

      <%!-- Monsoon Night: grand Japanese pagoda, temple eaves, torii, lanterns & animated rain --%>
      <div class="theme-scene scene-monsoon">
        <div class="monsoon-mist" />
        <svg class="monsoon-skyline" viewBox="0 0 1440 640" preserveAspectRatio="xMidYMax slice">
          <defs>
            <radialGradient id="monsoonLanternGlow" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stop-color="#fbbf24" stop-opacity="0.52" />
              <stop offset="50%" stop-color="#f59e0b" stop-opacity="0.18" />
              <stop offset="100%" stop-color="#f59e0b" stop-opacity="0" />
            </radialGradient>
            <radialGradient id="monsoonCrimsonGlow" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stop-color="#fb7185" stop-opacity="0.45" />
              <stop offset="55%" stop-color="#e11d48" stop-opacity="0.14" />
              <stop offset="100%" stop-color="#e11d48" stop-opacity="0" />
            </radialGradient>
          </defs>

          <%!-- Distant misty hills & low town roofs (walls extend cleanly above roof arches) --%>
          <path
            fill="#090e1a"
            d="M0,640 L0,470 Q240,425 460,480 Q710,440 940,485 Q1180,430 1440,470 L1440,640 Z"
          />
          <g fill="#070b14">
            <rect x="445" y="528" width="135" height="112" />
            <path d="M425,548 Q512,530 600,548 L575,525 L450,525 Z" />
            <rect x="615" y="548" width="110" height="92" />
            <path d="M600,564 Q670,548 740,564 L720,545 L620,545 Z" />
            <rect x="820" y="534" width="145" height="106" />
            <path d="M800,553 Q892,534 985,553 L960,530 L825,530 Z" />
          </g>
          <g fill="#f59e0b" opacity="0.38">
            <rect x="488" y="566" width="14" height="18" rx="1" />
            <rect x="515" y="566" width="14" height="18" rx="1" />
            <rect x="874" y="570" width="16" height="18" rx="1" />
            <rect x="902" y="570" width="16" height="18" rx="1" />
          </g>

          <%!-- LEFT: Grand two-story Japanese Machiya / Temple Hall + Torii Gate --%>
          <g>
            <%!-- Ambient warm lantern halos --%>
            <circle cx="145" cy="495" r="95" fill="url(#monsoonLanternGlow)" />
            <circle cx="315" cy="495" r="65" fill="url(#monsoonCrimsonGlow)" />

            <%!-- Upper story wall drawn first & extending up under the roof ridge (zero gap) --%>
            <rect x="32" y="272" width="268" height="145" fill="#060a14" />
            <g class="monsoon-lanterns" fill="#fbbf24" opacity="0.8">
              <rect x="64" y="326" width="46" height="54" rx="1" />
              <rect x="142" y="326" width="46" height="54" rx="1" />
              <rect x="220" y="326" width="46" height="54" rx="1" />
            </g>
            <g stroke="#060a14" stroke-width="2.5">
              <path d="M87,326 V380 M64,344 H110 M64,362 H110" />
              <path d="M165,326 V380 M142,344 H188 M142,362 H188" />
              <path d="M243,326 V380 M220,344 H266 M220,362 H266" />
            </g>

            <%!-- Upper irimoya hip-and-gable roof overlapping upper wall --%>
            <path
              fill="#050810"
              d="M-20,315 Q165,286 355,315 L312,258 Q165,240 20,258 Z"
            />
            <path
              d="M-24,313 Q165,284 358,313"
              fill="none"
              stroke="#1e293b"
              stroke-width="3"
              stroke-linecap="round"
            />
            <rect x="38" y="246" width="254" height="11" rx="2" fill="#04070d" />
            <path d="M22,252 L42,240 L48,256 Z M308,252 L288,240 L282,256 Z" fill="#050810" />

            <%!-- Ground-floor wall drawn before lower roof & extending up under eaves (zero gap) --%>
            <rect x="18" y="394" width="320" height="216" fill="#050811" />
            <g class="monsoon-lanterns" fill="#f59e0b" opacity="0.86">
              <rect x="52" y="458" width="68" height="118" rx="1" />
              <rect x="146" y="458" width="68" height="118" rx="1" />
              <rect x="240" y="458" width="60" height="118" rx="1" />
            </g>
            <g stroke="#050811" stroke-width="3">
              <path d="M75,458 V576 M97,458 V576 M52,488 H120 M52,518 H120 M52,548 H120" />
              <path d="M169,458 V576 M191,458 V576 M146,488 H214 M146,518 H214 M146,548 H214" />
              <path d="M260,458 V576 M280,458 V576 M240,488 H300 M240,518 H300 M240,548 H300" />
            </g>
            <rect x="10" y="576" width="342" height="12" fill="#03050a" />
            <rect x="18" y="394" width="12" height="216" fill="#03050a" />
            <rect x="128" y="394" width="12" height="216" fill="#03050a" />
            <rect x="222" y="394" width="12" height="216" fill="#03050a" />
            <rect x="316" y="394" width="12" height="216" fill="#03050a" />

            <%!-- Lower sweeping eaves roof overlapping ground-floor wall --%>
            <path
              fill="#04070e"
              d="M-30,432 Q185,396 392,432 L348,392 Q185,375 18,392 Z"
            />
            <path
              d="M-32,430 Q185,394 396,430"
              fill="none"
              stroke="#1e293b"
              stroke-width="3"
              stroke-linecap="round"
            />

            <%!-- Hanging glowing paper chochin lanterns under eaves --%>
            <g class="monsoon-lantern-sway">
              <line x1="42" y1="428" x2="42" y2="444" stroke="#1e293b" stroke-width="1.5" />
              <ellipse cx="42" cy="456" rx="9" ry="13" fill="#fb7185" opacity="0.92" />
              <line x1="34" y1="452" x2="50" y2="452" stroke="#881337" stroke-width="1.2" />
              <line x1="34" y1="460" x2="50" y2="460" stroke="#881337" stroke-width="1.2" />

              <line x1="336" y1="428" x2="336" y2="446" stroke="#1e293b" stroke-width="1.5" />
              <ellipse cx="336" cy="458" rx="9" ry="13" fill="#fbbf24" opacity="0.92" />
              <line x1="328" y1="454" x2="344" y2="454" stroke="#78350f" stroke-width="1.2" />
              <line x1="328" y1="462" x2="344" y2="462" stroke="#78350f" stroke-width="1.2" />
            </g>

            <%!-- Flanking Torii gate silhouette --%>
            <g fill="#050810">
              <path d="M352,482 Q408,472 464,482 L456,470 Q408,464 360,470 Z" />
              <rect x="366" y="492" width="84" height="8" />
              <rect x="378" y="478" width="11" height="132" />
              <rect x="427" y="478" width="11" height="132" />
              <rect x="403" y="478" width="10" height="16" />
            </g>
          </g>

          <%!-- RIGHT: Grand 5-Tier Gojunoto Pagoda (all tier walls extend above roof arches) --%>
          <g>
            <circle cx="1225" cy="410" r="145" fill="url(#monsoonLanternGlow)" />

            <%!-- Sorin spire & decorative rings --%>
            <g fill="#060912" stroke="#1e293b" stroke-width="1">
              <rect x="1221" y="34" width="8" height="124" />
              <circle cx="1225" cy="46" r="5" />
              <rect x="1214" y="64" width="22" height="3" />
              <rect x="1214" y="74" width="22" height="3" />
              <rect x="1214" y="84" width="22" height="3" />
              <rect x="1214" y="94" width="22" height="3" />
              <rect x="1212" y="104" width="26" height="4" />
              <path d="M1208,154 L1225,134 L1242,154 Z" />
            </g>

            <%!-- Tier 5 wall + roof --%>
            <rect x="1175" y="158" width="100" height="78" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1130,192 Q1225,168 1320,192 L1278,152 Q1225,144 1172,152 Z"
            />
            <path d="M1128,191 Q1225,167 1322,191" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 4 wall + roof --%>
            <rect x="1162" y="232" width="126" height="82" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1108,268 Q1225,240 1342,268 L1292,224 Q1225,214 1158,224 Z"
            />
            <path d="M1106,267 Q1225,239 1344,267" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 3 wall + roof --%>
            <rect x="1148" y="312" width="154" height="86" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1085,352 Q1225,320 1365,352 L1306,304 Q1225,294 1144,304 Z"
            />
            <path d="M1083,351 Q1225,319 1367,351" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 2 wall + roof --%>
            <rect x="1134" y="396" width="182" height="92" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1062,440 Q1225,404 1388,440 L1320,388 Q1225,376 1130,388 Z"
            />
            <path d="M1060,439 Q1225,403 1390,439" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 1 (ground hall) wall + roof --%>
            <rect x="1118" y="484" width="214" height="126" fill="#050811" />
            <path
              fill="#04070e"
              d="M1035,532 Q1225,492 1415,532 L1338,476 Q1225,462 1112,476 Z"
            />
            <path d="M1033,531 Q1225,491 1417,531" fill="none" stroke="#1e293b" stroke-width="3" />

            <%!-- Glowing shoji windows across pagoda tiers --%>
            <g class="monsoon-lanterns" fill="#fbbf24" opacity="0.82">
              <rect x="1196" y="196" width="20" height="24" rx="1" />
              <rect x="1234" y="196" width="20" height="24" rx="1" />
              <rect x="1186" y="272" width="24" height="28" rx="1" />
              <rect x="1240" y="272" width="24" height="28" rx="1" />
              <rect x="1174" y="356" width="28" height="32" rx="1" />
              <rect x="1248" y="356" width="28" height="32" rx="1" />
              <rect x="1162" y="446" width="32" height="32" rx="1" />
              <rect x="1256" y="446" width="32" height="32" rx="1" />
              <rect x="1152" y="542" width="44" height="58" rx="1" />
              <rect x="1254" y="542" width="44" height="58" rx="1" />
            </g>
            <g stroke="#050811" stroke-width="2">
              <path d="M1206,196 V220 M1244,196 V220" />
              <path d="M1198,272 V300 M1252,272 V300 M1186,286 H1210 M1240,286 H1264" />
              <path d="M1188,356 V388 M1262,356 V388 M1174,372 H1202 M1248,372 H1276" />
              <path d="M1178,446 V478 M1272,446 V478 M1162,462 H1194 M1256,462 H1288" />
              <path d="M1174,542 V600 M1276,542 V600 M1152,562 H1196 M1152,580 H1196 M1254,562 H1298 M1254,580 H1298" />
            </g>

            <%!-- Pagoda eaves hanging lanterns --%>
            <g class="monsoon-lantern-sway">
              <line x1="1062" y1="530" x2="1062" y2="546" stroke="#1e293b" stroke-width="1.5" />
              <ellipse cx="1062" cy="558" rx="8" ry="12" fill="#fbbf24" opacity="0.9" />
              <line x1="1388" y1="530" x2="1388" y2="546" stroke="#1e293b" stroke-width="1.5" />
              <ellipse cx="1388" cy="558" rx="8" ry="12" fill="#fb7185" opacity="0.9" />
            </g>
          </g>

          <%!-- Rain-wet street & subtle warm lantern reflections along bottom --%>
          <rect x="0" y="608" width="1440" height="32" fill="#03050a" />
          <g opacity="0.22" fill="#f59e0b">
            <ellipse cx="150" cy="624" rx="95" ry="4" />
            <ellipse cx="336" cy="626" rx="34" ry="3" />
            <ellipse cx="1225" cy="624" rx="115" ry="4" />
          </g>
        </svg>

        <%!-- Rainfall rendered IN FRONT of the skyline so drops visibly streak past lanterns & eaves --%>
        <div class="monsoon-rain monsoon-rain-1" />
        <div class="monsoon-rain monsoon-rain-2" />
        <div class="monsoon-streaks">
          <span class="rain-streak rs1" />
          <span class="rain-streak rs2" />
          <span class="rain-streak rs3" />
          <span class="rain-streak rs4" />
          <span class="rain-streak rs5" />
          <span class="rain-streak rs6" />
          <span class="rain-streak rs7" />
          <span class="rain-streak rs8" />
          <span class="rain-streak rs9" />
          <span class="rain-streak rs10" />
        </div>
      </div>

      <%!-- Volcano: erupting calderas, molten glow, rising embers & falling debris --%>
      <div class="theme-scene scene-volcano">
        <div class="volcano-glow" />
        <div class="volcano-embers">
          <span class="ember e1" />
          <span class="ember e2" />
          <span class="ember e3" />
          <span class="ember e4" />
          <span class="ember e5" />
          <span class="ember e6" />
          <span class="ember e7" />
          <span class="ember e8" />
        </div>
        <div class="volcano-debris">
          <span class="debris d1" />
          <span class="debris d2" />
          <span class="debris d3" />
          <span class="debris d4" />
          <span class="debris d5" />
          <span class="debris d6" />
        </div>
        <svg class="volcano-peaks" viewBox="0 0 1440 300" preserveAspectRatio="none">
          <defs>
            <radialGradient id="craterGlow" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stop-color="#fde047" stop-opacity="0.95" />
              <stop offset="45%" stop-color="#f97316" stop-opacity="0.7" />
              <stop offset="100%" stop-color="#dc2626" stop-opacity="0" />
            </radialGradient>
          </defs>
          <ellipse class="crater-pulse" cx="310" cy="145" rx="95" ry="48" fill="url(#craterGlow)" />
          <ellipse class="crater-pulse" cx="1140" cy="128" rx="115" ry="56" fill="url(#craterGlow)" />
          <path
            fill="#120706"
            d="M0,300 L0,255 L195,165 L275,148 L345,148 L430,170 L610,250 L850,238 L1065,130 L1115,126 L1165,126 L1225,138 L1440,248 L1440,300 Z"
          />
          <path
            d="M295,148 Q304,195 282,245 M324,148 Q336,188 354,230 M1130,126 Q1115,180 1086,238 M1152,126 Q1172,175 1196,225"
            fill="none"
            stroke="#f97316"
            stroke-width="3"
            stroke-linecap="round"
            opacity="0.72"
          />
        </svg>
      </div>

      <%!-- Aquarium: sunbeams, coral, swaying kelp, bubbles & swimming fish --%>
      <div class="theme-scene scene-aquarium">
        <div class="aquarium-rays" />
        <div class="aquarium-bubbles">
          <span class="bubble b1" />
          <span class="bubble b2" />
          <span class="bubble b3" />
          <span class="bubble b4" />
          <span class="bubble b5" />
          <span class="bubble b6" />
          <span class="bubble b7" />
        </div>

        <div class="fish fish-1">
          <svg viewBox="0 0 64 34" class="w-16 h-9">
            <path d="M14,17 Q28,3 48,14 L60,7 L56,17 L60,27 L48,20 Q28,31 14,17 Z" fill="#fb923c" />
            <path d="M28,11 Q31,17 28,23" stroke="#fff7ed" stroke-width="3" fill="none" />
            <circle cx="21" cy="15" r="2" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-2">
          <svg viewBox="0 0 64 34" class="w-12 h-7">
            <path d="M14,17 Q28,4 47,14 L59,8 L55,17 L59,26 L47,20 Q28,30 14,17 Z" fill="#38bdf8" />
            <circle cx="21" cy="15" r="2" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-3">
          <svg viewBox="0 0 64 34" class="w-14 h-8">
            <path d="M50,17 Q36,3 16,14 L4,7 L8,17 L4,27 L16,20 Q36,31 50,17 Z" fill="#f472b6" />
            <circle cx="43" cy="15" r="2" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-4">
          <svg viewBox="0 0 64 34" class="w-10 h-6">
            <path d="M50,17 Q36,5 17,14 L5,9 L9,17 L5,25 L17,20 Q36,29 50,17 Z" fill="#facc15" />
            <circle cx="43" cy="15" r="1.8" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-5">
          <%!-- Striped teal-and-gold angelfish swimming right --%>
          <svg viewBox="0 0 64 52" class="w-12 h-10">
            <path
              d="M52,26 Q42,6 22,4 L26,20 L6,14 L14,26 L6,38 L26,32 L22,48 Q42,46 52,26 Z"
              fill="#2dd4bf"
            />
            <path d="M36,10 Q39,26 36,42" stroke="#facc15" stroke-width="3.2" fill="none" />
            <path d="M27,12 Q30,26 27,40" stroke="#0f766e" stroke-width="2.6" fill="none" />
            <circle cx="44" cy="24" r="2" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-6">
          <%!-- Violet reef tang swimming left --%>
          <svg viewBox="0 0 64 36" class="w-11 h-6">
            <path
              d="M12,18 Q26,3 48,14 L60,7 L55,18 L60,29 L48,22 Q26,33 12,18 Z"
              fill="#a78bfa"
            />
            <path d="M48,14 L60,7 L55,18 L60,29 L48,22 Z" fill="#fde047" opacity="0.9" />
            <circle cx="20" cy="16" r="2" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-7">
          <%!-- Tiny coral-orange schooling pair swimming right --%>
          <svg viewBox="0 0 84 40" class="w-16 h-8">
            <path
              d="M76,13 Q66,5 53,11 L45,7 L48,13 L45,19 L53,15 Q66,21 76,13 Z"
              fill="#fb7185"
            />
            <circle cx="71" cy="12" r="1.4" fill="#0f172a" />
            <path
              d="M44,27 Q34,19 21,25 L13,21 L16,27 L13,33 L21,29 Q34,35 44,27 Z"
              fill="#fda4af"
            />
            <circle cx="39" cy="26" r="1.4" fill="#0f172a" />
          </svg>
        </div>
        <div class="fish fish-8">
          <%!-- Mint-emerald reef fish swimming left --%>
          <svg viewBox="0 0 64 34" class="w-12 h-7">
            <path
              d="M13,17 Q28,4 47,13 L59,8 L54,17 L59,26 L47,21 Q28,30 13,17 Z"
              fill="#34d399"
            />
            <path d="M26,11 Q34,17 26,23" stroke="#a7f3d0" stroke-width="2.2" fill="none" />
            <circle cx="21" cy="15" r="1.9" fill="#0f172a" />
          </svg>
        </div>

        <%!-- Occasional sleek reef shark cruising right-to-left --%>
        <div class="aquarium-shark">
          <svg viewBox="0 0 180 76" class="w-44 h-[74px] drop-shadow-sm">
            <%!-- Crescent tail fin with gentle swish --%>
            <g class="shark-tail">
              <path d="M142,38 L174,14 L162,38 L172,58 L142,43 Z" fill="#475569" />
            </g>
            <%!-- Dorsal fin --%>
            <path d="M74,25 Q88,4 102,22 L92,29 Z" fill="#475569" />
            <%!-- Small second dorsal & pelvic fins --%>
            <path d="M126,31 L135,23 L138,34 Z" fill="#475569" />
            <path d="M112,48 L124,57 L128,47 Z" fill="#475569" />
            <%!-- Streamlined shark body --%>
            <path
              d="M8,38 Q26,21 72,22 Q116,23 148,37 Q116,52 68,51 Q28,50 8,38 Z"
              fill="#64748b"
            />
            <%!-- Pale counter-shaded underbelly --%>
            <path
              d="M14,40 Q42,50 88,49 Q116,48 138,41 Q104,44 64,43 Q34,43 14,40 Z"
              fill="#cbd5e1"
              opacity="0.85"
            />
            <%!-- Swept pectoral fin --%>
            <path d="M62,44 Q76,65 92,62 Q82,49 78,43 Z" fill="#475569" />
            <%!-- Gill slits & dark eye --%>
            <g stroke="#334155" stroke-width="1.5" stroke-linecap="round" opacity="0.85">
              <line x1="50" y1="33" x2="50" y2="41" />
              <line x1="54.5" y1="33" x2="54.5" y2="41" />
              <line x1="59" y1="33.5" x2="59" y2="40.5" />
            </g>
            <circle cx="29" cy="34" r="2.3" fill="#0f172a" />
            <circle cx="28.3" cy="33.3" r="0.7" fill="#f8fafc" />
            <path
              d="M18,42 Q26,44 35,42"
              fill="none"
              stroke="#334155"
              stroke-width="1.4"
              stroke-linecap="round"
            />
          </svg>
        </div>

        <%!-- Occasional octopus gliding left-to-right --%>
        <div class="aquarium-octopus">
          <svg viewBox="0 0 96 72" class="w-24 h-[72px] drop-shadow-sm octopus-body">
            <%!-- Trailing undulating tentacles --%>
            <g fill="none" stroke="#a855f7" stroke-width="4.2" stroke-linecap="round">
              <path d="M46,32 Q28,22 10,28" />
              <path d="M46,37 Q26,34 6,41" />
              <path d="M48,42 Q30,46 12,54" />
              <path d="M52,46 Q38,56 22,63" />
              <path d="M56,48 Q46,60 36,66" />
            </g>
            <g
              fill="none"
              stroke="#e9d5ff"
              stroke-width="1.3"
              stroke-dasharray="2 5"
              stroke-linecap="round"
              opacity="0.75"
            >
              <path d="M42,33 Q26,25 13,29" />
              <path d="M43,39 Q26,37 10,42" />
              <path d="M46,44 Q32,48 16,55" />
            </g>
            <%!-- Bulbous mantle & head facing right --%>
            <ellipse cx="64" cy="30" rx="22" ry="17" fill="#c084fc" />
            <ellipse cx="69" cy="25" rx="11" ry="7" fill="#d8b4fe" opacity="0.45" />
            <ellipse cx="56" cy="40" rx="14" ry="10" fill="#a855f7" />
            <%!-- Expressive eyes --%>
            <circle cx="67" cy="36" r="3.4" fill="#fff7ed" />
            <circle cx="68" cy="36" r="1.8" fill="#0f172a" />
            <circle cx="76" cy="34" r="3" fill="#fff7ed" />
            <circle cx="77" cy="34" r="1.6" fill="#0f172a" />
          </svg>
        </div>

        <svg class="aquarium-reef" viewBox="0 0 1440 240" preserveAspectRatio="none">
          <g class="kelp-sway" fill="#0d9488" opacity="0.5">
            <path d="M90,240 Q72,175 95,120 Q114,175 104,240 Z" />
            <path d="M125,240 Q145,180 120,105 Q102,168 112,240 Z" />
            <path d="M1315,240 Q1295,170 1320,105 Q1340,170 1328,240 Z" />
            <path d="M1355,240 Q1375,185 1350,125 Q1332,182 1342,240 Z" />
          </g>
          <g fill="#fb7185" opacity="0.45">
            <path d="M220,240 L220,185 Q205,165 215,155 Q228,165 230,185 L238,162 Q250,152 252,168 L244,240 Z" />
            <path d="M1185,240 L1185,180 Q1172,158 1184,150 Q1196,162 1198,180 L1210,155 Q1222,148 1222,165 L1210,240 Z" />
          </g>
          <path
            fill="#041923"
            d="M0,240 L0,210 Q180,192 360,212 Q540,228 720,208 Q920,190 1120,214 Q1290,228 1440,202 L1440,240 Z"
          />
        </svg>

        <%!-- Occasional reef crab crawling along the sandy seabed --%>
        <div class="aquarium-crab">
          <svg viewBox="0 0 76 52" class="w-[62px] h-[42px] drop-shadow-sm crab-scuttle">
            <%!-- Scurrying side legs --%>
            <g fill="none" stroke="#dc2626" stroke-width="2.4" stroke-linecap="round">
              <path d="M22,34 L12,38 L7,46" />
              <path d="M24,38 L15,43 L12,49" />
              <path d="M28,40 L22,46 L20,50" />
              <path d="M54,34 L64,38 L69,46" />
              <path d="M52,38 L61,43 L64,49" />
              <path d="M48,40 L54,46 L56,50" />
            </g>
            <%!-- Raised pinching claws --%>
            <g class="crab-claw">
              <path
                d="M22,28 Q12,20 12,12"
                fill="none"
                stroke="#dc2626"
                stroke-width="3"
                stroke-linecap="round"
              />
              <path
                d="M12,14 Q5,9 9,4 Q14,8 14,12 Q18,7 19,12 Q16,16 12,14 Z"
                fill="#ef4444"
              />
              <path
                d="M54,28 Q64,20 64,12"
                fill="none"
                stroke="#dc2626"
                stroke-width="3"
                stroke-linecap="round"
              />
              <path
                d="M64,14 Q71,9 67,4 Q62,8 62,12 Q58,7 57,12 Q60,16 64,14 Z"
                fill="#ef4444"
              />
            </g>
            <%!-- Stalked eyes --%>
            <line x1="32" y1="22" x2="30" y2="15" stroke="#dc2626" stroke-width="2" />
            <line x1="44" y1="22" x2="46" y2="15" stroke="#dc2626" stroke-width="2" />
            <circle cx="30" cy="14" r="2.6" fill="#fff7ed" />
            <circle cx="30" cy="14" r="1.4" fill="#0f172a" />
            <circle cx="46" cy="14" r="2.6" fill="#fff7ed" />
            <circle cx="46" cy="14" r="1.4" fill="#0f172a" />
            <%!-- Rounded crimson-orange shell --%>
            <ellipse cx="38" cy="32" rx="19" ry="12" fill="#ef4444" />
            <ellipse cx="38" cy="29" rx="13" ry="6.5" fill="#f97316" opacity="0.65" />
          </svg>
        </div>
      </div>

      <%!-- Aurora Borealis: multi-colored rippling curtains, vertical rays, stars & mountains --%>
      <div class="theme-scene scene-aurora">
        <div class="starfield" />
        <div class="aurora-sky-glow" />

        <%!-- Curtain 1: Primary sweeping emerald → cyan → violet northern lights ribbon --%>
        <svg
          class="aurora-curtain aurora-curtain-1"
          viewBox="0 0 1800 520"
          preserveAspectRatio="none"
        >
          <defs>
            <linearGradient id="auroraGrad1" x1="0%" y1="100%" x2="0%" y2="0%">
              <stop offset="0%" stop-color="#34d399" stop-opacity="0" />
              <stop offset="14%" stop-color="#34d399" stop-opacity="0.88" />
              <stop offset="36%" stop-color="#2dd4bf" stop-opacity="0.62" />
              <stop offset="64%" stop-color="#38bdf8" stop-opacity="0.34" />
              <stop offset="86%" stop-color="#a78bfa" stop-opacity="0.16" />
              <stop offset="100%" stop-color="#a78bfa" stop-opacity="0" />
            </linearGradient>
            <linearGradient id="auroraEdge1" x1="0%" y1="0%" x2="100%" y2="0%">
              <stop offset="0%" stop-color="#10b981" stop-opacity="0" />
              <stop offset="22%" stop-color="#34d399" stop-opacity="0.9" />
              <stop offset="52%" stop-color="#22d3ee" stop-opacity="0.85" />
              <stop offset="78%" stop-color="#6ee7b7" stop-opacity="0.9" />
              <stop offset="100%" stop-color="#a78bfa" stop-opacity="0" />
            </linearGradient>
          </defs>
          <path
            d="M-60,360 C180,290 360,410 620,330 C880,250 1080,380 1340,300 C1540,240 1690,320 1860,270 L1860,45 C1660,95 1480,25 1260,85 C1010,150 820,40 560,115 C320,185 150,70 -60,130 Z"
            fill="url(#auroraGrad1)"
          />
          <path
            d="M-60,352 C180,282 360,402 620,322 C880,242 1080,372 1340,292 C1540,232 1690,312 1860,262"
            fill="none"
            stroke="url(#auroraEdge1)"
            stroke-width="14"
            stroke-linecap="round"
            opacity="0.72"
          />
        </svg>

        <%!-- Curtain 2: High-altitude violet → magenta/rose → teal secondary ribbon --%>
        <svg
          class="aurora-curtain aurora-curtain-2"
          viewBox="0 0 1800 520"
          preserveAspectRatio="none"
        >
          <defs>
            <linearGradient id="auroraGrad2" x1="0%" y1="100%" x2="0%" y2="0%">
              <stop offset="0%" stop-color="#22d3ee" stop-opacity="0" />
              <stop offset="18%" stop-color="#22d3ee" stop-opacity="0.65" />
              <stop offset="45%" stop-color="#8b5cf6" stop-opacity="0.58" />
              <stop offset="72%" stop-color="#ec4899" stop-opacity="0.38" />
              <stop offset="90%" stop-color="#f43f5e" stop-opacity="0.16" />
              <stop offset="100%" stop-color="#f43f5e" stop-opacity="0" />
            </linearGradient>
            <linearGradient id="auroraEdge2" x1="0%" y1="0%" x2="100%" y2="0%">
              <stop offset="0%" stop-color="#8b5cf6" stop-opacity="0" />
              <stop offset="28%" stop-color="#a78bfa" stop-opacity="0.8" />
              <stop offset="58%" stop-color="#f472b6" stop-opacity="0.75" />
              <stop offset="82%" stop-color="#22d3ee" stop-opacity="0.75" />
              <stop offset="100%" stop-color="#8b5cf6" stop-opacity="0" />
            </linearGradient>
          </defs>
          <path
            d="M-60,300 C210,375 430,245 710,320 C990,395 1210,255 1490,330 C1660,370 1750,310 1860,295 L1860,30 C1690,75 1510,120 1320,65 C1060,-5 860,130 610,60 C350,-10 170,115 -60,65 Z"
            fill="url(#auroraGrad2)"
          />
          <path
            d="M-60,294 C210,369 430,239 710,314 C990,389 1210,249 1490,324 C1660,364 1750,304 1860,289"
            fill="none"
            stroke="url(#auroraEdge2)"
            stroke-width="11"
            stroke-linecap="round"
            opacity="0.65"
          />
        </svg>

        <%!-- Curtain 3: Tighter lower dancing mint → electric green → rose-violet fold --%>
        <svg
          class="aurora-curtain aurora-curtain-3"
          viewBox="0 0 1800 460"
          preserveAspectRatio="none"
        >
          <defs>
            <linearGradient id="auroraGrad3" x1="0%" y1="100%" x2="0%" y2="0%">
              <stop offset="0%" stop-color="#6ee7b7" stop-opacity="0" />
              <stop offset="15%" stop-color="#34d399" stop-opacity="0.82" />
              <stop offset="42%" stop-color="#10b981" stop-opacity="0.48" />
              <stop offset="70%" stop-color="#c084fc" stop-opacity="0.28" />
              <stop offset="88%" stop-color="#f472b6" stop-opacity="0.14" />
              <stop offset="100%" stop-color="#f472b6" stop-opacity="0" />
            </linearGradient>
          </defs>
          <path
            d="M-40,335 C220,260 440,365 760,290 C1040,225 1290,345 1570,275 C1700,242 1780,275 1860,255 L1860,60 C1680,105 1470,40 1210,105 C960,168 740,55 460,125 C250,178 110,95 -40,145 Z"
            fill="url(#auroraGrad3)"
          />
        </svg>

        <%!-- Shimmering vertical auroral light rays drifting across the curtains --%>
        <div class="aurora-rays aurora-rays-1" />
        <div class="aurora-rays aurora-rays-2" />

        <svg class="horizon-mountains" viewBox="0 0 1440 220" preserveAspectRatio="none">
          <path
            fill="#071321"
            opacity="0.72"
            d="M0,220 L0,152 L190,104 L360,150 L540,86 L730,144 L910,96 L1090,152 L1270,80 L1440,126 L1440,220 Z"
          />
          <path
            fill="#040811"
            d="M0,220 L0,175 L150,120 L290,170 L460,95 L630,165 L800,110 L960,165 L1140,88 L1310,160 L1440,128 L1440,220 Z"
          />
        </svg>
      </div>

      <%!-- Orbital Space: stars, curved Earth horizon glow, shooting star --%>
      <div class="theme-scene scene-orbital">
        <div class="starfield" />
        <div class="shooting-star" />
        <div class="earth-horizon" />
      </div>

      <%!-- Packet Sniffer: faint hex & TCP telemetry along outer desktop margins --%>
      <div class="theme-scene scene-packet-sniffer">
        <div class="packet-col packet-col-left hidden xl:block font-mono text-[11px] leading-5">
          <div class="packet-stream">
            0x004a  SYN  10.0.4.12:443 -> 172.67.147.96  len=64<br />
            0x004b  TLSv1.3 ClientHello ALPN h2<br />
            0x004c  DNS AAAA zacharydarland.com -> NOERROR<br />
            0x004d  ACK  seq=3918201 win=65535<br /> 0x004e  WS   /live/websocket 101 Switching<br />
            0x004f  PING rtt=14.2ms ttl=58<br /> 0x0050  SPF  v=spf1 ~all PASS<br />
            0x0051  DMARC p=reject ALIGNED<br /> 0x0052  BEAM :inet_res lookup :mx ok<br />
            0x0053  Ecto SELECT count(*) FROM subscribers<br />
            0x004a  SYN  10.0.4.12:443 -> 172.67.147.96  len=64<br />
            0x004b  TLSv1.3 ClientHello ALPN h2<br />
            0x004c  DNS AAAA zacharydarland.com -> NOERROR<br />
            0x004d  ACK  seq=3918201 win=65535<br /> 0x004e  WS   /live/websocket 101 Switching<br />
            0x004f  PING rtt=14.2ms ttl=58<br />
          </div>
        </div>
        <div class="packet-col packet-col-right hidden xl:block font-mono text-[11px] leading-5">
          <div class="packet-stream packet-stream-slow">
            45 00 00 3c 1c 46 40 00 40 06 b1 e6<br /> ac 10 0a 63 ac 10 0a 0c d4 31 01 bb<br />
            16 03 01 02 00 01 00 01 fc 03 03 8f<br /> 50 48 58 20 4c 49 56 45 56 49 45 57<br />
            4f 4b 20 32 30 30 20 48 54 54 50 32<br /> 7a 61 63 68 61 72 79 64 61 72 6c 61<br />
            45 00 00 3c 1c 46 40 00 40 06 b1 e6<br /> ac 10 0a 63 ac 10 0a 0c d4 31 01 bb<br />
            16 03 01 02 00 01 00 01 fc 03 03 8f<br /> 50 48 58 20 4c 49 56 45 56 49 45 57<br />
          </div>
        </div>
      </div>

      <%!-- Outrun Synthwave: sliced retro sun + mountains + scrolling perspective grid --%>
      <div class="theme-scene scene-outrun">
        <div class="outrun-sun" />
        <svg class="outrun-mountains" viewBox="0 0 1440 160" preserveAspectRatio="none">
          <path
            fill="#0d051a"
            d="M0,160 L0,120 L160,55 L320,120 L480,45 L640,115 L790,62 L940,118 L1120,40 L1290,115 L1440,70 L1440,160 Z"
          />
        </svg>
        <div class="outrun-grid-wrap">
          <svg class="outrun-grid-rays" viewBox="0 0 1440 240" preserveAspectRatio="none">
            <g stroke="#22d3ee" stroke-width="1.2" opacity="0.42">
              <line x1="720" y1="0" x2="-360" y2="240" />
              <line x1="720" y1="0" x2="-120" y2="240" />
              <line x1="720" y1="0" x2="80" y2="240" />
              <line x1="720" y1="0" x2="260" y2="240" />
              <line x1="720" y1="0" x2="420" y2="240" />
              <line x1="720" y1="0" x2="570" y2="240" />
              <line x1="720" y1="0" x2="720" y2="240" />
              <line x1="720" y1="0" x2="870" y2="240" />
              <line x1="720" y1="0" x2="1020" y2="240" />
              <line x1="720" y1="0" x2="1180" y2="240" />
              <line x1="720" y1="0" x2="1360" y2="240" />
              <line x1="720" y1="0" x2="1560" y2="240" />
              <line x1="720" y1="0" x2="1800" y2="240" />
            </g>
          </svg>
          <span class="outrun-hline hl1" />
          <span class="outrun-hline hl2" />
          <span class="outrun-hline hl3" />
          <span class="outrun-hline hl4" />
          <span class="outrun-hline hl5" />
          <span class="outrun-hline hl6" />
          <span class="outrun-hline hl7" />
          <span class="outrun-hline hl8" />
        </div>
      </div>

      <%!-- Red-Rock Dusk: stars, drifting clouds, 3-layer Southwest canyon mesas --%>
      <div class="theme-scene scene-red-rock">
        <div class="starfield starfield-faint" />
        <div class="desert-cloud desert-cloud-1" />
        <div class="desert-cloud desert-cloud-2" />
        <svg class="red-rock-mesas" viewBox="0 0 1440 280" preserveAspectRatio="none">
          <path
            fill="#4c1d1b"
            opacity="0.65"
            d="M0,280 L0,180 L160,180 L195,125 L360,125 L395,185 L620,185 L655,140 L820,140 L850,192 L1110,192 L1145,115 L1330,115 L1365,185 L1440,185 L1440,280 Z"
          />
          <path
            fill="#280e11"
            d="M0,280 L0,220 L110,220 L135,175 L265,175 L290,225 L520,225 L550,190 L690,190 L720,230 L980,230 L1015,168 L1175,168 L1205,222 L1440,222 L1440,280 Z"
          />
        </svg>
      </div>
    </div>
    """
  end
end
