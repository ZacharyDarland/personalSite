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

      <%!-- Corgi Mode subtle paw pattern --%>
      <div class="theme-scene scene-corgi" />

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
          <span class="rain-streak rs11" />
          <span class="rain-streak rs12" />
        </div>
        <svg class="monsoon-skyline" viewBox="0 0 1440 640" preserveAspectRatio="xMidYMax slice">
          <defs>
            <radialGradient id="monsoonMoonHalo" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stop-color="#93c5fd" stop-opacity="0.16" />
              <stop offset="55%" stop-color="#38bdf8" stop-opacity="0.06" />
              <stop offset="100%" stop-color="#0b101d" stop-opacity="0" />
            </radialGradient>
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

          <%!-- Subtle diffused moonlit storm glow behind center-right --%>
          <circle cx="960" cy="185" r="240" fill="url(#monsoonMoonHalo)" />

          <%!-- Distant misty hills & low town roofs (keeps center calm for readable prose) --%>
          <path
            fill="#090e1a"
            d="M0,640 L0,470 Q240,425 460,480 Q710,440 940,485 Q1180,430 1440,470 L1440,640 Z"
          />
          <g fill="#070b14">
            <rect x="445" y="545" width="135" height="95" />
            <path d="M425,548 Q512,530 600,548 L575,525 L450,525 Z" />
            <rect x="615" y="562" width="110" height="78" />
            <path d="M600,564 Q670,548 740,564 L720,545 L620,545 Z" />
            <rect x="820" y="550" width="145" height="90" />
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

            <%!-- Upper irimoya hip-and-gable roof --%>
            <path
              fill="#050810"
              d="M-20,315 Q165,286 355,315 L312,258 Q165,240 20,258 Z"
            />
            <%!-- Roof ridge & upturned corner finials --%>
            <path
              d="M-24,313 Q165,284 358,313"
              fill="none"
              stroke="#1e293b"
              stroke-width="3"
              stroke-linecap="round"
            />
            <rect x="38" y="246" width="254" height="11" rx="2" fill="#04070d" />
            <path d="M22,252 L42,240 L48,256 Z M308,252 L288,240 L282,256 Z" fill="#050810" />

            <%!-- Upper story timber & shoji gallery --%>
            <rect x="32" y="310" width="268" height="96" fill="#060a14" />
            <g class="monsoon-lanterns" fill="#fbbf24" opacity="0.8">
              <rect x="64" y="326" width="46" height="54" rx="1" />
              <rect x="142" y="326" width="46" height="54" rx="1" />
              <rect x="220" y="326" width="46" height="54" rx="1" />
            </g>
            <%!-- Shoji wooden lattice mullions --%>
            <g stroke="#060a14" stroke-width="2.5">
              <path d="M87,326 V380 M64,344 H110 M64,362 H110" />
              <path d="M165,326 V380 M142,344 H188 M142,362 H188" />
              <path d="M243,326 V380 M220,344 H266 M220,362 H266" />
            </g>

            <%!-- Lower sweeping eaves roof --%>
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

            <%!-- Ground-floor wooden hall, columns & glowing shoji doors --%>
            <rect x="18" y="428" width="320" height="182" fill="#050811" />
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
            <%!-- Veranda deck & posts --%>
            <rect x="10" y="576" width="342" height="12" fill="#03050a" />
            <rect x="18" y="428" width="12" height="182" fill="#03050a" />
            <rect x="128" y="428" width="12" height="182" fill="#03050a" />
            <rect x="222" y="428" width="12" height="182" fill="#03050a" />
            <rect x="316" y="428" width="12" height="182" fill="#03050a" />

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

          <%!-- RIGHT: Grand 5-Tier Gojunoto Pagoda with Sorin Spire & Glowing Lattices --%>
          <g>
            <%!-- Pagoda warm aura --%>
            <circle cx="1225" cy="410" r="145" fill="url(#monsoonLanternGlow)" />

            <%!-- Sorin spire & decorative rings --%>
            <g fill="#060912" stroke="#1e293b" stroke-width="1">
              <rect x="1221" y="34" width="8" height="118" />
              <circle cx="1225" cy="46" r="5" />
              <rect x="1214" y="64" width="22" height="3" />
              <rect x="1214" y="74" width="22" height="3" />
              <rect x="1214" y="84" width="22" height="3" />
              <rect x="1214" y="94" width="22" height="3" />
              <rect x="1212" y="104" width="26" height="4" />
              <path d="M1208,150 L1225,134 L1242,150 Z" />
            </g>

            <%!-- Tier 5 (top) --%>
            <rect x="1175" y="182" width="100" height="44" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1130,192 Q1225,168 1320,192 L1278,152 Q1225,144 1172,152 Z"
            />
            <path d="M1128,191 Q1225,167 1322,191" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 4 --%>
            <rect x="1162" y="256" width="126" height="50" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1108,268 Q1225,240 1342,268 L1292,224 Q1225,214 1158,224 Z"
            />
            <path d="M1106,267 Q1225,239 1344,267" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 3 --%>
            <rect x="1148" y="338" width="154" height="54" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1085,352 Q1225,320 1365,352 L1306,304 Q1225,294 1144,304 Z"
            />
            <path d="M1083,351 Q1225,319 1367,351" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 2 --%>
            <rect x="1134" y="424" width="182" height="58" fill="#060a14" />
            <path
              fill="#04070e"
              d="M1062,440 Q1225,404 1388,440 L1320,388 Q1225,376 1130,388 Z"
            />
            <path d="M1060,439 Q1225,403 1390,439" fill="none" stroke="#1e293b" stroke-width="2.5" />

            <%!-- Tier 1 (ground hall) --%>
            <rect x="1118" y="514" width="214" height="96" fill="#050811" />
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
            <%!-- Lattice mullions on pagoda windows --%>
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
      </div>

      <%!-- Aurora Borealis: rippling northern lights + stars + mountains --%>
      <div class="theme-scene scene-aurora">
        <div class="starfield" />
        <div class="aurora-ribbon aurora-1" />
        <div class="aurora-ribbon aurora-2" />
        <div class="aurora-ribbon aurora-3" />
        <svg class="horizon-mountains" viewBox="0 0 1440 220" preserveAspectRatio="none">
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
          <div class="outrun-grid" />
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
