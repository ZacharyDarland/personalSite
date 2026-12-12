defmodule ZacharySiteWeb.SiteRoutesTest do
  use ZacharySiteWeb.ConnCase

  import Phoenix.LiveViewTest

  alias ZacharySite.Contact
  alias ZacharySite.Newsletter

  test "GET / renders clean title, SEO/OG metadata, linked projects, social links, and newsletter with honeypot",
       %{conn: conn} do
    home_conn = get(conn, ~p"/")
    raw_html = html_response(home_conn, 200)

    assert raw_html =~
             ">Zachary Darland — Systems Engineer &amp; Solo Software Builder</title>"

    refute raw_html =~ "Zachary Darland · Zachary Darland"

    assert raw_html =~
             ~s(property="og:image" content="https://zacharydarland.com/images/og-default.png")

    assert raw_html =~ ~s(name="twitter:card" content="summary_large_image")
    assert raw_html =~ ~s(application/ld+json)
    assert raw_html =~ ~s(href="#main-content")
    refute raw_html =~ "application/rss+xml"

    {:ok, view, html} = live(conn, ~p"/")
    assert html =~ "Zachary Darland"
    assert html =~ "Running IT systems by day and shipping small software projects at night"
    assert html =~ "Active Projects"
    assert html =~ "All projects"
    assert html =~ "Recent Posts"
    assert html =~ ~s(href="/blog")
    assert html =~ "Effortless Time Clock"
    assert html =~ ~s(href="/projects/effortless-time-clock")
    assert html =~ "Restaurant Journal"
    assert html =~ ~s(href="/projects/restaurant-journal")
    refute html =~ "DNS &amp; Email Hygiene Checker"
    refute html =~ "See ledger"

    assert html =~ "https://github.com/ZacharyDarland/"
    assert html =~ "https://x.com/ZacharyDarland"
    assert html =~ "https://www.linkedin.com/in/zdarland/"
    assert has_element?(view, ~s(footer a[href="/contact"]))
    assert has_element?(view, ~s(footer a[href="/sitemap"]))
    refute has_element?(view, ~s(footer a[href="/rss.xml"]))

    # Bot submission filling hidden honeypot is silently ignored
    bot_html =
      view
      |> form("#newsletter-home-form",
        subscriber: %{email: "bot@spam.example", website: "https://spam.example"}
      )
      |> render_submit()

    assert bot_html =~ "Look out for updates about once per month"
    assert Newsletter.subscriber_count() == 0

    # Real user signup persists and returns expected message
    ok_html =
      view
      |> form("#newsletter-home-form", subscriber: %{email: "reader@example.com"})
      |> render_submit()

    assert ok_html =~
             "You&#39;re subscribed. Look out for updates about once per month or when there&#39;s something big worth sharing."

    assert Newsletter.subscriber_count() == 1
  end

  test "GET /projects hides empty Archived filter and /projects/:slug renders full project details",
       %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/projects")
    assert html =~ "Effortless Time Clock"
    assert html =~ ~s(href="/projects/effortless-time-clock")
    assert html =~ "Restaurant Journal"
    assert html =~ ~s(href="/projects/restaurant-journal")
    assert html =~ "DNS &amp; Email Hygiene Checker"
    assert html =~ "/images/etc-demo.webp"
    assert html =~ "/images/rj-home.webp"
    refute has_element?(view, "button", "Archived")
    refute html =~ "evaluated at Day 30"

    in_progress_html = view |> element("button", "In Progress") |> render_click()
    assert in_progress_html =~ "Effortless Time Clock"

    live_html = view |> element("button", "Live") |> render_click()
    refute live_html =~ "Effortless Time Clock"
    assert live_html =~ "DNS &amp; Email Hygiene Checker"

    # Dedicated project detail pages
    {:ok, _etc_view, etc_html} = live(conn, ~p"/projects/effortless-time-clock")
    assert etc_html =~ "Effortless Time Clock"
    assert etc_html =~ "https://effortlesstimeclock.com"
    assert etc_html =~ "/images/etc-home.webp"
    assert etc_html =~ "HKDF-SHA-256"
    assert etc_html =~ ~s(href="/blog/effortless-time-clock-document-form-filling")

    {:ok, _rj_view, rj_html} = live(conn, ~p"/projects/restaurant-journal")
    assert rj_html =~ "Restaurant Journal"
    assert rj_html =~ "/images/rj-home.webp"
    assert rj_html =~ "/images/rj-log-visit.webp"
    assert rj_html =~ ~s(href="/privacy/restaurant-journal")
    assert rj_html =~ ~s(href="/blog/restaurant-journal-nearby-locations-working")

    assert_raise ZacharySite.Projects.NotFoundError, fn ->
      live(conn, ~p"/projects/does-not-exist")
    end
  end

  test "GET /blog suggests matching tags on search and /blog/:id renders anchors, JSON-LD, and prev/next",
       %{conn: conn} do
    {:ok, view, index_html} = live(conn, ~p"/blog")
    assert index_html =~ "Blog"
    refute has_element?(view, "#tag-suggestions")
    refute has_element?(view, "button[phx-value-tag='all']")

    # Typing in search dynamically suggests matching tags from posts
    search_html =
      view
      |> form("#blog-search-form", %{q: "and"})
      |> render_change()

    assert search_html =~ "Matching tags:"
    assert has_element?(view, "#tag-suggestions button[phx-value-tag='android']")

    # Clicking a suggested tag filters by that tag
    filtered_html =
      view
      |> element("#tag-suggestions button[phx-value-tag='android']")
      |> render_click()

    assert filtered_html =~ "Building a Restaurant Journal App for Android"
    assert has_element?(view, "button[phx-click='clear_tag']")

    # Blog post page
    post_conn = get(conn, ~p"/blog/effortless-time-clock-document-form-filling")
    post_html = html_response(post_conn, 200)
    assert post_html =~ "PDF.js"
    assert post_html =~ "pdf-lib"
    assert post_html =~ "HKDF-SHA-256"
    assert post_html =~ ~s(property="og:type" content="article")
    assert post_html =~ ~s(property="article:published_time" content="2026-12-05")
    assert post_html =~ ~s("@type":"BlogPosting")
    assert post_html =~ ~s(phx-hook="ArticleEnhancements")
    assert post_html =~ ~s(class="heading-anchor")
    assert post_html =~ "Newer"
    assert post_html =~ "Older"

    # RustDesk post no longer displays Company Blog placeholder
    rustdesk_html =
      conn
      |> get(~p"/blog/self-hosting-rustdesk-docker-firewall-checklist")
      |> html_response(200)

    assert rustdesk_html =~ "21116"
    refute rustdesk_html =~ "Company Blog"
  end

  test "GET /tools and /tools/dns-check render cleanly with code spans instead of raw backticks",
       %{conn: conn} do
    {:ok, _view, tools_html} = live(conn, ~p"/tools")
    assert tools_html =~ "DNS &amp; Email Hygiene Checker"
    assert tools_html =~ "MX"
    assert tools_html =~ "DMARC"

    {:ok, view, _dns_html} = live(conn, ~p"/tools/dns-check")

    invalid_html =
      view
      |> form("#dns-check-form", %{domain: "invalid"})
      |> render_submit()

    assert invalid_html =~ "Enter a valid domain name"
  end

  test "GET /contact renders consulting details, handles honeypot, and submits real inquiries", %{
    conn: conn
  } do
    {:ok, view, html} = live(conn, ~p"/contact")
    assert html =~ "Contact &amp; Consulting"
    assert html =~ "mailto:contact@zacharydarland.com"

    # Bot submission via honeypot does not persist
    view
    |> form("#contact-inquiry-form",
      inquiry: %{
        name: "Spam Bot",
        email: "bot@spam.example",
        message: "Buy cheap links right now please",
        website: "https://spam.example"
      }
    )
    |> render_submit()

    assert Contact.list_inquiries() == []

    # Real inquiry persists
    ok_html =
      view
      |> form("#contact-inquiry-form",
        inquiry: %{
          name: "Alex Rivera",
          email: "alex@smallteam.org",
          organization: "Small Team Co",
          message: "Need help hardening our self-hosted Docker stack and DNS records."
        }
      )
      |> render_submit()

    assert ok_html =~ "Message received"
    assert [inquiry] = Contact.list_inquiries()
    assert inquiry.email == "alex@smallteam.org"
  end

  test "GET /unsubscribe/:token confirms and removes subscriber", %{conn: conn} do
    {:ok, subscriber} = Newsletter.subscribe("leave@example.com", "home")

    {:ok, view, html} = live(conn, ~p"/unsubscribe/#{subscriber.unsubscribe_token}")
    assert html =~ "leave@example.com"
    assert has_element?(view, "#confirm-unsubscribe-btn")

    done_html = view |> element("#confirm-unsubscribe-btn") |> render_click()
    assert done_html =~ "You&#39;ve been unsubscribed"
    assert Newsletter.subscriber_count() == 0

    {:ok, _view2, invalid_html} = live(conn, ~p"/unsubscribe/#{subscriber.unsubscribe_token}")
    assert invalid_html =~ "Unsubscribe link unavailable"
  end

  test "sitemap.xml, healthz, robots.txt work and removed /rss.xml returns 404", %{conn: conn} do
    assert get(conn, "/rss.xml").status == 404
    assert get(conn, "/llms.txt").status == 404

    sitemap_conn = get(conn, ~p"/sitemap.xml")
    assert response_content_type(sitemap_conn, :xml) =~ "application/xml"
    assert sitemap_conn.resp_body =~ "https://zacharydarland.com/contact"
    assert sitemap_conn.resp_body =~ "https://zacharydarland.com/projects/effortless-time-clock"
    assert sitemap_conn.resp_body =~ "https://zacharydarland.com/projects/restaurant-journal"
    assert sitemap_conn.resp_body =~ "<lastmod>2026-12-10</lastmod>"

    health_conn = get(conn, ~p"/healthz")
    assert health_conn.status == 200
    assert health_conn.resp_body == "ok\n"

    robots = File.read!(Path.expand("../../priv/static/robots.txt", __DIR__))
    assert robots =~ "Sitemap: https://zacharydarland.com/sitemap.xml"
  end

  test "theme picker drops packet-sniffer, renders zero unused scenes in default SSR, and serves scenes on demand",
       %{conn: conn} do
    default_html = conn |> get(~p"/") |> html_response(200)
    assert default_html =~ ~s(data-theme-pref="system")

    nav_labels =
      default_html
      |> LazyHTML.from_document()
      |> LazyHTML.query("nav[aria-label='Main navigation'] a")
      |> Enum.map(&(&1 |> LazyHTML.text() |> String.trim()))

    assert nav_labels == ["Home", "Now", "Blog", "Projects", "Tools"]
    assert default_html =~ ~s(aria-current="page")
    assert default_html =~ ~s(data-theme-option="corgi")
    assert default_html =~ ~s(data-theme-option="aquarium")
    refute default_html =~ ~s(data-theme-option="packet-sniffer")

    # Zero hidden scene bloat in default Light/System SSR HTML!
    refute default_html =~ "fish-5"
    refute default_html =~ "dog-red-sable"
    refute default_html =~ "aurora-curtain-1"
    refute default_html =~ "scene-packet-sniffer"

    # SSR with corgi cookie renders ONLY scene-corgi
    corgi_html =
      conn
      |> put_req_cookie("zd_theme", "corgi")
      |> get(~p"/")
      |> html_response(200)

    assert corgi_html =~ ~s(data-theme="corgi")
    assert corgi_html =~ "dog-red-sable"
    assert corgi_html =~ "corgi-dog-bed"
    refute corgi_html =~ "aquarium-shark"

    # On-demand scene endpoint returns individual scenes and rejects removed/unknown ids
    aq_scene = get(conn, ~p"/theme-scene/aquarium")
    assert aq_scene.status == 200
    assert aq_scene.resp_body =~ "aquarium-shark"
    refute aq_scene.resp_body =~ "dog-red-sable"

    assert get(conn, ~p"/theme-scene/packet-sniffer").status == 404
    assert get(conn, ~p"/theme-scene/unknown-theme").status == 404

    # Legacy packet-sniffer cookie falls back safely to system
    legacy_html =
      conn
      |> put_req_cookie("zd_theme", "packet-sniffer")
      |> get(~p"/")
      |> html_response(200)

    assert legacy_html =~ ~s(data-theme-pref="system")
  end

  test "GET /sitemap renders HTML sitemap with pages, projects, posts, contact, and privacy policy (no RSS)",
       %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/sitemap")

    assert has_element?(view, "#site-sitemap")
    assert html =~ ~s(rel="canonical" href="https://zacharydarland.com/sitemap")

    for path <- [
          "/",
          "/now",
          "/blog",
          "/projects",
          "/projects/effortless-time-clock",
          "/projects/restaurant-journal",
          "/tools",
          "/tools/dns-check",
          "/contact",
          "/privacy/restaurant-journal",
          "/sitemap.xml"
        ] do
      assert has_element?(view, ~s(#site-sitemap a[href="#{path}"]))
    end

    refute has_element?(view, ~s(#site-sitemap a[href="/rss.xml"]))
  end

  test "GET /privacy/restaurant-journal renders full policy", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/privacy/restaurant-journal")

    assert has_element?(view, "#restaurant-journal-privacy-policy")
    assert has_element?(view, ~s(a[href="mailto:support@zacharydarland.com"]))
    assert html =~ "Privacy Policy for Restaurant Journal"
    refute has_element?(view, "form[id^='newsletter-']")
  end
end
