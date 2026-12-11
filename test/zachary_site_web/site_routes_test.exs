defmodule ZacharySiteWeb.SiteRoutesTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  alias ZacharySite.Newsletter

  test "GET / renders updated copy, active projects, real social links, and subscribes", %{
    conn: conn
  } do
    {:ok, view, html} = live(conn, ~p"/")
    assert html =~ "Zachary Darland"
    assert html =~ "Running IT systems by day and shipping small software projects at night"
    assert html =~ "Active Projects"
    assert html =~ "Blog"
    assert html =~ ~s(href="/blog")
    assert html =~ "Writing"
    assert html =~ "Effortless Time Clock"
    assert html =~ ~s(href="/blog/effortless-time-clock-document-form-filling")
    assert html =~ "Restaurant Journal (Working Title)"
    refute html =~ "DNS &amp; Email Hygiene Checker"

    assert html =~
             "Signing Up an App for Google Play and the Apple App Store: The Solo Dev Checklist"

    assert html =~
             "Effortless Time Clock Update: Import, Fill, and Save Documents in One Clean Swoop"

    assert html =~ "Restaurant Journal Update: Nearby Locations Are Finally Importing"
    assert html =~ "Building a Restaurant Journal App for Android"
    assert html =~ "Corgi Time: An Interactive Dog Park Theme for the Site"
    refute html =~ "Auditing Roster Drift"
    assert html =~ "https://github.com/ZacharyDarland/"
    assert html =~ "https://x.com/ZacharyDarland"
    assert html =~ "https://www.linkedin.com/in/zdarland/"
    assert has_element?(view, ~s(footer a[href="/sitemap"]))
    refute has_element?(view, ~s(footer a[href="/sitemap.xml"]))
    refute has_element?(view, ~s(footer a[href="/rss.xml"]))
    refute has_element?(view, ~s(footer a[href="/llms.txt"]))
    assert html =~ ~s(rel="icon" type="image/svg+xml" href="/favicon.svg")

    refute html =~ "client-error"
    refute html =~ "server-error"
    refute html =~ "Built with Elixir"
    refute html =~ "Try DNS Hygiene Tool"
    refute html =~ "Active Bets"
    refute html =~ "K-12 Roster Drift Auditor"
    refute html =~ "(Google Workspace, Canvas LMS, FACTS SIS, Linux)"

    assert view
           |> form("#newsletter-home-form", subscriber: %{email: "reader@example.com"})
           |> render_submit() =~ "Subscribed."

    assert Newsletter.subscriber_count() == 1
  end

  test "GET /projects shows real projects and filters by status", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/projects")
    assert html =~ "Effortless Time Clock"
    assert html =~ ~s(href="/blog/effortless-time-clock-document-form-filling")
    assert html =~ "Restaurant Journal (Working Title)"
    assert html =~ "DNS &amp; Email Hygiene Checker"
    refute html =~ "K-12 Roster Drift Auditor"
    refute html =~ ">zacharydarland.com<"

    in_progress_html = view |> element("button", "In Progress") |> render_click()
    assert in_progress_html =~ "Effortless Time Clock"

    live_html = view |> element("button", "Live") |> render_click()
    refute live_html =~ "Effortless Time Clock"

    archived_html = view |> element("button", "Archived") |> render_click()
    assert archived_html =~ "Nothing archived yet"
  end

  test "GET /blog and /blog/:id render NimblePublisher posts with canonical links", %{
    conn: conn
  } do
    {:ok, _view, index_html} = live(conn, ~p"/blog")

    assert index_html =~
             "Writeups for interesting issues I&#39;ve come across and build logs from my projects"

    assert index_html =~
             "Signing Up an App for Google Play and the Apple App Store: The Solo Dev Checklist"

    assert index_html =~
             "Effortless Time Clock Update: Import, Fill, and Save Documents in One Clean Swoop"

    assert index_html =~ "Restaurant Journal Update: Nearby Locations Are Finally Importing"
    assert index_html =~ "Building a Restaurant Journal App for Android"
    assert index_html =~ "Corgi Time: An Interactive Dog Park Theme for the Site"
    assert index_html =~ "Building Effortless Time Clock"
    assert index_html =~ "Self-Hosting RustDesk With Docker Compose"
    assert index_html =~ "Setting up a Linux VM on a Google Pixel 8"
    refute index_html =~ "Auditing Roster Drift"

    conn = get(conn, ~p"/blog/signing-up-for-google-play-and-apple-app-store")
    stores_html = html_response(conn, 200)

    assert stores_html =~
             "Signing Up an App for Google Play and the Apple App Store: The Solo Dev Checklist"

    assert stores_html =~ "Google Play"
    assert stores_html =~ "Apple Developer Program"
    assert stores_html =~ "12"

    assert stores_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/signing-up-for-google-play-and-apple-app-store")

    conn = get(conn, ~p"/blog/effortless-time-clock-document-form-filling")
    etc_doc_html = html_response(conn, 200)
    assert etc_doc_html =~ "Effortless Time Clock Update"
    assert etc_doc_html =~ "one clean swoop"

    assert etc_doc_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/effortless-time-clock-document-form-filling")

    conn = get(conn, ~p"/blog/restaurant-journal-nearby-locations-working")
    rj_loc_html = html_response(conn, 200)
    assert rj_loc_html =~ "Restaurant Journal Update"
    assert rj_loc_html =~ "nearby locations"

    assert rj_loc_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/restaurant-journal-nearby-locations-working")

    conn = get(conn, ~p"/blog/building-a-restaurant-journal-android-app")
    rj_html = html_response(conn, 200)
    assert rj_html =~ "Building a Restaurant Journal App for Android"
    assert rj_html =~ "GPS"
    assert rj_html =~ "menu"

    assert rj_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/building-a-restaurant-journal-android-app")

    conn = get(conn, ~p"/blog/introducing-corgi-time-theme")
    corgi_html = html_response(conn, 200)
    assert corgi_html =~ "Corgi Time: An Interactive Dog Park Theme for the Site"
    assert corgi_html =~ "Princess"
    assert corgi_html =~ "Willow"
    assert corgi_html =~ "Pepita"

    assert corgi_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/introducing-corgi-time-theme")

    conn = get(conn, ~p"/blog/building-effortless-time-clock")
    etc_html = html_response(conn, 200)
    assert etc_html =~ "Building Effortless Time Clock"
    assert etc_html =~ "effortlesstimeclock.com"

    assert etc_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/building-effortless-time-clock")

    conn = get(conn, ~p"/blog/setting-up-a-linux-vm-on-a-google-pixel-8")
    pixel_html = html_response(conn, 200)
    assert pixel_html =~ "Setting up a Linux VM on a Google Pixel 8"

    assert pixel_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/setting-up-a-linux-vm-on-a-google-pixel-8")

    conn = get(conn, ~p"/blog/self-hosting-rustdesk-docker-firewall-checklist")
    show_html = html_response(conn, 200)
    assert show_html =~ "21116"
    refute show_html =~ "MeshCentral"

    assert show_html =~
             ~s(rel="canonical" href="https://zacharydarland.com/blog/self-hosting-rustdesk-docker-firewall-checklist")
  end

  test "GET /tools and /tools/dns-check render and validate input", %{conn: conn} do
    {:ok, _view, tools_html} = live(conn, ~p"/tools")
    assert tools_html =~ "Small online utilities built for a variety of occasions."
    assert tools_html =~ "DNS &amp; Email Hygiene Checker"
    refute tools_html =~ "K-12 Roster Drift Auditor"

    {:ok, view, _dns_html} = live(conn, ~p"/tools/dns-check")

    invalid_html =
      view
      |> form("#dns-check-form", %{domain: "invalid"})
      |> render_submit()

    assert invalid_html =~ "Enter a valid domain name"
  end

  test "machine-readable feeds (/rss.xml, /sitemap.xml, /healthz) return 200", %{
    conn: conn
  } do
    rss_conn = get(conn, ~p"/rss.xml")
    assert response_content_type(rss_conn, :xml) =~ "application/rss+xml"
    assert rss_conn.resp_body =~ "<rss version=\"2.0\""

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/signing-up-for-google-play-and-apple-app-store"

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/effortless-time-clock-document-form-filling"

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/restaurant-journal-nearby-locations-working"

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/building-a-restaurant-journal-android-app"

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/introducing-corgi-time-theme"

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/building-effortless-time-clock"

    assert rss_conn.resp_body =~
             "https://zacharydarland.com/blog/self-hosting-rustdesk-docker-firewall-checklist"

    sitemap_conn = get(conn, ~p"/sitemap.xml")
    assert response_content_type(sitemap_conn, :xml) =~ "application/xml"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/signing-up-for-google-play-and-apple-app-store"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/effortless-time-clock-document-form-filling"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/restaurant-journal-nearby-locations-working"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/building-a-restaurant-journal-android-app"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/introducing-corgi-time-theme"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/building-effortless-time-clock"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/self-hosting-rustdesk-docker-firewall-checklist"

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/blog/setting-up-a-linux-vm-on-a-google-pixel-8"

    assert sitemap_conn.resp_body =~ "https://zacharydarland.com/sitemap"
    refute sitemap_conn.resp_body =~ "llms.txt"

    refute sitemap_conn.resp_body =~ "auditing-gws-canvas-facts-roster-drift"

    assert get(conn, "/llms.txt").status == 404

    health_conn = get(conn, ~p"/healthz")
    assert health_conn.status == 200
    assert health_conn.resp_body == "ok\n"

    favicon_conn = get(conn, ~p"/favicon.svg")
    assert favicon_conn.status == 200
    assert favicon_conn.resp_body =~ "<svg"
    assert favicon_conn.resp_body =~ "ZD monogram"
  end

  test "theme picker renders all themes and zd_theme cookie persists SSR theme", %{conn: conn} do
    default_html = conn |> get(~p"/") |> html_response(200)
    assert default_html =~ ~s(data-theme-pref="system")
    assert default_html =~ "overflow-x-clip"
    assert default_html =~ "max-sm:flex-wrap"
    assert default_html =~ "max-sm:justify-between"
    assert default_html =~ "max-w-[calc(100vw-2rem)]"

    nav_labels =
      default_html
      |> LazyHTML.from_document()
      |> LazyHTML.query("nav[aria-label='Main navigation'] a")
      |> Enum.map(&(&1 |> LazyHTML.text() |> String.trim()))

    assert nav_labels == ["Home", "Now", "Writing", "Projects", "Tools"]
    assert default_html =~ "Theme"
    assert default_html =~ ~s(data-theme-option="tokyo-midnight")
    assert default_html =~ ~s(data-theme-option="aquarium")
    assert default_html =~ "fish-5"
    assert default_html =~ "aquarium-shark"
    assert default_html =~ "aquarium-octopus"
    assert default_html =~ "aquarium-crab"
    assert default_html =~ ~s(data-theme-option="volcano")
    assert default_html =~ ~s(data-theme-option="monsoon")
    assert default_html =~ ~s(data-theme-option="aurora")
    assert default_html =~ "aurora-curtain-1"
    assert default_html =~ "aurora-curtain-2"
    assert default_html =~ "aurora-curtain-3"
    assert default_html =~ "aurora-rays-1"
    assert default_html =~ ~s(data-theme-option="outrun")
    assert default_html =~ ~s(data-theme-option="red-rock")
    assert default_html =~ ~s(data-theme-option="corgi")
    assert default_html =~ "Corgi Time"
    refute default_html =~ "Corgi Mode"
    assert default_html =~ "Default"
    refute default_html =~ "Craft &amp; Style"
    refute default_html =~ "Living Scenes"
    assert default_html =~ ~s(data-theme-option="heavy-metal")
    assert default_html =~ "Heavy Metal"
    assert default_html =~ ~s(data-theme-option="retro-os")
    assert default_html =~ ~s(data-theme-option="crt-amber")
    assert default_html =~ ~s(data-theme-option="forest")
    assert default_html =~ ~s(data-theme-option="orbital")
    assert default_html =~ ~s(data-theme-option="packet-sniffer")
    refute default_html =~ "Follows your OS light or dark setting"
    assert default_html =~ "dog-red-sable"
    assert default_html =~ "dog-white-head"
    assert default_html =~ "dog-chihuahua"
    assert default_html =~ "corgi-dog-bed"
    assert default_html =~ "corgi-water-dish"
    assert default_html =~ "corgi-food-bowl"
    assert default_html =~ ~s(data-food-item="steak")
    assert default_html =~ ~s(data-food-item="chicken")
    assert default_html =~ ~s(data-food-item="fish")
    assert default_html =~ ~s(data-food-item="ham")
    assert default_html =~ "corgi-tennis-ball"
    assert default_html =~ "corgi-frisbee"
    assert default_html =~ "corgi-rabbit"
    assert default_html =~ "data-treats-layer"
    assert default_html =~ "data-hearts-layer"
    assert default_html =~ "data-dog-speech"

    aquarium_html =
      conn
      |> put_req_cookie("zd_theme", "aquarium")
      |> get(~p"/")
      |> html_response(200)

    assert aquarium_html =~ ~s(data-theme-pref="aquarium")
    assert aquarium_html =~ ~s(data-theme="aquarium")

    invalid_html =
      conn
      |> put_req_cookie("zd_theme", "invalid-theme")
      |> get(~p"/")
      |> html_response(200)

    assert invalid_html =~ ~s(data-theme-pref="system")
  end

  test "GET /sitemap renders HTML sitemap with pages, posts, privacy policy, and feeds", %{
    conn: conn
  } do
    {:ok, view, html} = live(conn, ~p"/sitemap")

    assert has_element?(view, "#site-sitemap")
    assert html =~ ~s(rel="canonical" href="https://zacharydarland.com/sitemap")

    for path <- ["/", "/now", "/blog", "/projects", "/tools", "/tools/dns-check"] do
      assert has_element?(view, ~s(#site-sitemap a[href="#{path}"]))
    end

    assert has_element?(
             view,
             ~s(#site-sitemap a[href="/blog/signing-up-for-google-play-and-apple-app-store"])
           )

    assert has_element?(
             view,
             ~s(#site-sitemap a[href="/blog/effortless-time-clock-document-form-filling"])
           )

    assert has_element?(
             view,
             ~s(#site-sitemap a[href="/blog/building-a-restaurant-journal-android-app"])
           )

    assert has_element?(
             view,
             ~s(#site-sitemap a[href="/privacy/restaurant-journal"]),
             "Restaurant Journal Privacy Policy"
           )

    for href <- ["/rss.xml", "/sitemap.xml"] do
      assert has_element?(view, ~s(#site-sitemap a[href="#{href}"]))
    end

    refute has_element?(view, ~s(#site-sitemap a[href="/llms.txt"]))
  end

  test "GET /privacy/restaurant-journal renders full policy and is linked only from sitemaps",
       %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/privacy/restaurant-journal")

    assert has_element?(view, "#restaurant-journal-privacy-policy")
    assert has_element?(view, ~s(a[href="mailto:support@zacharydarland.com"]))
    assert has_element?(view, ~s(a[href="https://policies.google.com/privacy"]))
    assert has_element?(view, ~s(a[href="https://www.apple.com/legal/privacy/"]))

    assert html =~
             ~s(rel="canonical" href="https://zacharydarland.com/privacy/restaurant-journal")

    assert html =~ "Privacy Policy for Restaurant Journal"
    assert html =~ "December 8, 2026"
    assert html =~ "Darland Family Softworks"
    assert html =~ "1. Information Stored Locally on Your Device"
    assert html =~ "2. Device Permissions We Request"
    assert html =~ "3. Third-Party Services Used Today"
    assert html =~ "4. Planned Future Features (Opt-In Only)"
    assert html =~ "5. Data Retention, Control, and Deletion"
    assert html =~ "6. Data Security"
    assert html =~ "7. Children&#39;s Privacy"
    assert html =~ "8. Changes to This Privacy Policy"

    refute html =~ "[Your Name"
    refute html =~ "[your-support-email"
    refute has_element?(view, "form[id^='newsletter-']")

    {:ok, sitemap_view, _sitemap_html} = live(conn, ~p"/sitemap")
    assert has_element?(sitemap_view, ~s(#site-sitemap a[href="/privacy/restaurant-journal"]))

    sitemap_conn = get(conn, ~p"/sitemap.xml")

    assert sitemap_conn.resp_body =~
             "https://zacharydarland.com/privacy/restaurant-journal"

    for path <- ["/", "/projects", "/blog", "/tools", "/now", "/rss.xml"] do
      resp = get(conn, path)
      assert resp.status == 200
      refute resp.resp_body =~ "/privacy/restaurant-journal"
    end
  end
end
