%{
  title: "Auditing Roster Drift Across FACTS SIS, Canvas LMS, and Google Workspace",
  tags: ~w(edtech sysadmin security),
  description: "The four recurring account and enrollment mismatches between K-12 SIS, LMS, and Google Workspace exports—and how to audit them cleanly without storing student PII.",
  canonical_url: "https://zacharydarland.com/blog/auditing-gws-canvas-facts-roster-drift",
  cross_post_target: "Company Blog"
}
---

Every semester start—and quietly every few weeks in between—schools running **FACTS SIS**, **Canvas LMS**, and **Google Workspace (Chromebooks)** run into the same silent problem: your three directories stop agreeing on who is actually enrolled.

Enterprise identity sync platforms solve this for thousands of dollars a year, but small and mid-sized schools usually run on a 1-person IT team (or a part-time consultant) stitching CSV exports together with `VLOOKUP`. Here is the checklist I run before grading periods and Chromebook check-ins.

## The Four Drift Failures That Show Up Every Semester

1. **Withdrawn Students Left Active in Google Workspace:**
   A student withdraws in FACTS on Tuesday. By Friday, their Canvas courses are concluded, yet their `@school.example.org` Google account is still active in the main Chromebook OU—still holding a license and able to sign into school hardware.
2. **Missing Canvas Provisioning:**
   Mid-semester transfers get added to FACTS and issued a Chromebook, then sit in class wondering why they cannot access half their Canvas courses because their `sis_user_id` never made the batch import.
3. **SIS ID ↔ Email Collisions:**
   A nickname change or manual account creation leaves `jsmith@school.example.org` mapped to SIS ID `1042` in Canvas, while FACTS has `john.smith@school.example.org` on `1042`. Gradebook passback silently breaks.
4. **Case & Alias Drift:**
   Mixed-case emails (`JSmith@school.example.org`) or legacy domain aliases create duplicate user rows when scripts perform naive exact-string joins.

## A Safe, Ephemeral Local Diff Pattern

Before writing any bulk `gam` or Canvas SIS import, keep your audit **read-only** and **strictly local** (nothing uploaded to random third-party SaaS tools). Normalize every email (`String.trim/1` + `String.downcase/1`) and compare sets keyed by both `sis_id` and `email`.

Here is the core Elixir pattern I use when inspecting CSV exports in memory:

```elixir
defmodule RosterDiff do
  def normalize_email(nil), do: ""
  def normalize_email(email), do: email |> String.trim() |> String.downcase()

  def orphaned_gws_accounts(sis_active_emails, gws_active_rows) do
    active_set = MapSet.new(sis_active_emails, &normalize_email/1)

    Enum.filter(gws_active_rows, fn row ->
      email = normalize_email(row["Primary Email"])
      email != "" and not MapSet.member?(active_set, email)
    end)
  end
end
```

Keeping the check read-only first is deliberate: you never want an automated sync script suspending an active teacher or principal because an SIS export filtered by the wrong term.

## Pre-Semester Verification Checklist

- [ ] Export **Active** and **Withdrawn** student rosters from FACTS SIS (include `sis_id`, `email`, `grade_level`, `status`).
- [ ] Export Google Workspace users (include `Primary Email`, `Status`, `Org Unit Path`).
- [ ] Export Canvas provisioning users/enrollments (`user_id`, `login_id`, `email`, `status`).
- [ ] Flag any **GWS Active** user whose SIS status is `Withdrawn` or `Graduated` → move to `/Alumni` or `/Suspended` OU via GAM.
- [ ] Flag any **SIS Active** user missing from Canvas or mismatched on `sis_id`.
- [ ] Re-verify Chromebook OU policies for any newly moved accounts.
