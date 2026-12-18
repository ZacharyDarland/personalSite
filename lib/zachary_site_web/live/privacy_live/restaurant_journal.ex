defmodule ZacharySiteWeb.PrivacyLive.RestaurantJournal do
  @moduledoc """
  Privacy policy page for Restaurant Journal, discoverable via /sitemap and /sitemap.xml.
  """
  use ZacharySiteWeb, :live_view

  alias ZacharySiteWeb.SEO

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, SEO.page_title("Privacy Policy — Restaurant Journal"))
     |> assign(
       :meta_description,
       "Privacy Policy for Restaurant Journal by Darland Family Softworks."
     )
     |> assign(:canonical_url, "https://zacharydarland.com/privacy/restaurant-journal")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_path="/privacy/restaurant-journal" container={:narrow}>
      <article id="restaurant-journal-privacy-policy" class="space-y-6">
        <div class="site-divider space-y-4 border-b pb-6">
          <p class="site-accent-text font-mono text-xs uppercase tracking-wider">
            Privacy Policy · Restaurant Journal
          </p>

          <h1 class="site-heading text-2xl sm:text-3xl font-bold tracking-tight">
            Privacy Policy for Restaurant Journal
          </h1>

          <dl class="site-card p-4 grid gap-3 sm:grid-cols-3 text-xs sm:text-sm">
            <div>
              <dt class="site-subtle font-mono text-[11px] uppercase tracking-wider">
                Effective Date
              </dt>
              <dd class="site-heading mt-0.5 font-medium">December 8, 2026</dd>
            </div>

            <div>
              <dt class="site-subtle font-mono text-[11px] uppercase tracking-wider">
                Developer
              </dt>
              <dd class="site-heading mt-0.5 font-medium">Darland Family Softworks</dd>
            </div>

            <div>
              <dt class="site-subtle font-mono text-[11px] uppercase tracking-wider">
                Contact
              </dt>
              <dd class="mt-0.5 font-medium">
                <a
                  href="mailto:support@zacharydarland.com"
                  class="site-accent-text hover:underline underline-offset-4 break-all"
                >
                  support@zacharydarland.com
                </a>
              </dd>
            </div>
          </dl>
        </div>

        <div class="article-prose">
          <p>
            Restaurant Journal ("the App," "we," "our," or "us") is designed as a private,
            local-first dining journal. This Privacy Policy explains what information the App
            accesses, how it is stored and used today, how planned optional features will handle
            data if introduced in the future, and the choices you have over your information.
          </p>

          <h2>1. Information Stored Locally on Your Device</h2>
          <p>
            By default, Restaurant Journal stores your journal data exclusively on your device
            using local app storage and an on-device SQLite database:
          </p>
          <ul>
            <li>
              <strong>Journal Entries:</strong>
              Restaurant names, addresses, cuisine types, visit dates, star ratings, experience
              notes, dish names, dish verdicts, and dish notes you enter.
            </li>
            <li>
              <strong>Photos:</strong>
              Menu photos, dish photos, and restaurant cover photos that you take, choose from your
              photo library, or cache from restaurant search results. Photos captured or picked in
              the App are compressed and saved locally in WebP format with EXIF metadata (such as
              embedded camera/location tags) removed.
            </li>
            <li>
              <strong>Optional Visit Coordinates:</strong>
              If you log a visit while offline and location permission is enabled, your device's
              approximate GPS coordinates may be stored locally with that visit to help match the
              restaurant later.
            </li>
            <li>
              <strong>App Preferences:</strong> Your chosen display theme (Light, Dark, or System).
            </li>
            <li>
              <strong>Optional Account Profile (Local):</strong>
              If you choose to sign in with Apple or Google, your basic profile details (provider
              user identifier, display name, and email address, if shared by the provider) are stored
              locally in encrypted device storage (iOS Keychain / Android Keystore via Expo
              SecureStore).
            </li>
          </ul>

          <h2>2. Device Permissions We Request</h2>
          <p>
            All permissions are optional and requested only when you use the related feature:
          </p>
          <ul>
            <li>
              <strong>Location (While Using the App):</strong>
              Used only in the foreground to detect nearby restaurants around you and calculate
              distances when searching or logging a visit. We do not collect or track your location
              in the background. You can deny location access and enter restaurant details manually.
            </li>
            <li>
              <strong>Camera:</strong>
              Used only when you choose to take a menu, dish, or restaurant cover photo. The App
              does not request microphone or audio recording permissions.
            </li>
            <li>
              <strong>Photo Library:</strong>
              Used only when you choose to attach existing photos from your device to a restaurant,
              visit, or dish.
            </li>
          </ul>
          <p>
            You can revoke any permission at any time in your device's system settings.
          </p>

          <h2>3. Third-Party Services Used Today</h2>
          <p>
            Restaurant Journal does not include third-party advertising networks, cross-app
            tracking, or behavioral analytics SDKs, and we do not sell or rent your personal data.
          </p>
          <p>
            The App communicates with the following third-party services only when you use the
            corresponding features:
          </p>
          <ul>
            <li>
              <strong>Google Places API (New):</strong>
              When you look up nearby restaurants, search for a restaurant by name, or fetch a
              restaurant's cover photo, the App sends your current foreground coordinates (when
              location permission is granted) and/or your search query to Google
              (<code>places.googleapis.com</code>) to return restaurant matches and cover imagery.
              Google's handling of this data is governed by the <a
                href="https://policies.google.com/privacy"
                target="_blank"
                rel="noopener noreferrer"
              >Google Privacy Policy</a>.
            </li>
            <li>
              <strong>Sign in with Apple (iOS, Optional):</strong>
              If you choose to sign in on iOS, authentication is handled by Apple and returns only
              the identifier, name, and email address (including Apple's Hide My Email relay address,
              if you choose it) that you authorize. Governed by the <a
                href="https://www.apple.com/legal/privacy/"
                target="_blank"
                rel="noopener noreferrer"
              >Apple Privacy Policy</a>.
            </li>
            <li>
              <strong>Google Sign-In (Android / Web, Optional):</strong>
              If you choose to sign in with Google, authentication is handled by Google OAuth and
              retrieves only your basic account profile (user ID, display name, and email address)
              from Google's UserInfo endpoint. Governed by the <a
                href="https://policies.google.com/privacy"
                target="_blank"
                rel="noopener noreferrer"
              >Google Privacy Policy</a>.
            </li>
          </ul>

          <h2>4. Planned Future Features (Opt-In Only)</h2>
          <p>
            The current version of Restaurant Journal operates offline-first with your journal
            stored locally on your device. In future updates, we plan to introduce optional features.
            None of the following data transfers occur unless and until those features are released
            and you explicitly opt in:
          </p>
          <ul>
            <li>
              <strong>Optional Cloud Backup &amp; Multi-Device Sync (Planned):</strong>
              We plan to offer an optional account-linked cloud backup and sync feature so you can
              back up your restaurants, visits, dish notes, and photos and restore or sync them
              across devices. If you opt in once available, your journal data and photos will be
              transmitted over encrypted HTTPS connections and stored securely with our cloud
              hosting/storage providers solely to provide backup and sync for your account.
            </li>
            <li>
              <strong>Optional Pro Upgrade / In-App Purchases (Planned):</strong>
              Any future paid upgrade will be processed directly by the Apple App Store or Google
              Play Store (and, if applicable, a privacy-compliant purchase receipt validation
              service). We will never receive or store your credit card or payment account details.
            </li>
            <li>
              <strong>Optional Friends / Sharing Features (Planned):</strong>
              If we add optional social or friends features in the future, participation and any
              sharing of dining notes will be strictly opt-in.
            </li>
          </ul>
          <p>
            We will update this Privacy Policy before introducing any new feature that collects,
            stores, or shares personal data off-device.
          </p>

          <h2>5. Data Retention, Control, and Deletion</h2>
          <p>You remain in full control of your data:</p>
          <ul>
            <li>
              <strong>Edit or Delete Content:</strong>
              You can edit or delete visits, dish notes, photos, or entire restaurants directly
              inside the App at any time.
            </li>
            <li>
              <strong>Sign Out or Delete Account:</strong>
              If you signed in, you can sign out or delete your account profile at any time in the
              App via Settings &rarr; Your Account &rarr; Delete Account. Deleting your local account
              profile removes your stored profile from encrypted device storage without erasing your
              local journal unless you also delete your entries or uninstall the App.
            </li>
            <li>
              <strong>Complete Removal:</strong>
              Uninstalling Restaurant Journal from your device deletes all locally stored database
              records, preferences, and locally cached photos.
            </li>
            <li>
              <strong>Future Cloud Data Deletion:</strong>
              Once optional cloud backup/sync is introduced, using Delete Account in the App—or
              emailing <a href="mailto:support@zacharydarland.com">support@zacharydarland.com</a>—will
              permanently delete your server-side account profile, synced journal data, and backed-up
              photos.
            </li>
          </ul>

          <h2>6. Data Security</h2>
          <p>
            We use platform-provided security controls to protect your information, including
            HTTPS/TLS encryption for all network requests (such as Google Places lookups and sign-in
            flows), encrypted on-device storage (Keychain / Keystore) for account profile
            credentials, and stripping EXIF metadata from photos captured or imported in the App. No
            method of electronic storage or transmission is 100% secure, so we cannot guarantee
            absolute security.
          </p>

          <h2>7. Children's Privacy</h2>
          <p>
            Restaurant Journal is not directed to children under the age of 13 (or the applicable
            minimum age in your jurisdiction), and we do not knowingly collect personal information
            from children. If you believe a child has provided personal information through the
            App, please contact us at
            <a href="mailto:support@zacharydarland.com">support@zacharydarland.com</a>
            and we will promptly address it.
          </p>

          <h2>8. Changes to This Privacy Policy</h2>
          <p>
            We may update this Privacy Policy from time to time—for example, when we add optional
            cloud sync, in-app purchases, or new integrations. When we make changes, we will revise
            the Effective Date at the top of this page and publish the updated policy at the same
            URL.
          </p>
        </div>
      </article>
    </Layouts.app>
    """
  end
end
