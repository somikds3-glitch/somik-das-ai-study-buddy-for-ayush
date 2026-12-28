# Ayush Study Buddy — backend recording

## Decision
- **Supabase free tier, insert-only table.** Not Formspree: free plan is
  50 submissions/month and every event would arrive as an email — progress
  clicks would exhaust it and flood the inbox. Formspree stays only for
  "Ask Somik" email, as today.
- Recommended: a **new, separate free Supabase project** (Somik already has a
  Supabase account; no payment, no new account). Separate from Splitwiser so
  Ayush's data and the public anon key are isolated from expense data.
  Reusing the Splitwiser project would also work but is not recommended.
- No backend server, no login for Ayush, GitHub Pages unchanged.

## What gets recorded (every event + full progress snapshot + timestamps)
`session_start`, `diagnostic_selected`, `diagnostic_applied`,
`diagnostic_kept_full_route`, `stop_completed`, `stop_uncompleted`,
`stop_skipped`, `stop_unskipped`, `phase_skipped`, `phase_unskipped`,
`unskip_all`, `progress_reset`, `quiz_answer_selected`, `quiz_submitted`
(score + every answer, right/wrong), `ask_topic_entered`,
`ask_prompt_generated`, `ask_message_copied`, `ask_submitted`
(topic/message/name/optional email), `ask_sent`.
Each row: server `created_at`, device `client_ts`, `device_id`, `session_id`,
`payload`, and `state` = {done, skipped, best, level, next_stop} after the event.
Offline/failed sends queue in localStorage (max 500) and retry on next event/load.

## Setup needed (one-time, ~5 min, Somik login in cloud browser)
1. supabase.com → New project (free), name e.g. `ayush-study-buddy`, region Singapore.
2. SQL Editor → run `supabase-setup.sql`.
3. Project Settings → API → copy **Project URL** and **anon/publishable key**
   (public-safe: RLS allows INSERT only, no SELECT).
4. Put both into `RECORDING={url:"...",anonKey:"..."}` in `index.html`, push to
   GitHub repo `somik-das-ai-study-buddy-for-ayush` main, verify Pages.
   Until then recording is silently disabled and the site works as today.
5. Test: open site, skip a stop, check a row appears in Table Editor.

## Private view for Somik
Supabase dashboard → Table Editor → `ayush_study_events` (only Somik's login
can read; the website cannot). Useful SQL Editor queries:

```sql
-- Latest activity
select created_at, event_type, payload, state
from public.ayush_study_events order by created_at desc limit 50;

-- Current progress (latest snapshot)
select created_at, state from public.ayush_study_events
order by created_at desc limit 1;

-- Quiz history
select created_at, payload->>'score' as score, payload->'answers' as answers
from public.ayush_study_events where event_type='quiz_submitted'
order by created_at desc;

-- Questions asked
select created_at, payload->>'topic' as topic, payload->>'message' as message
from public.ayush_study_events where event_type='ask_submitted'
order by created_at desc;
```

## Caveats
- Anyone with the public anon key could insert junk rows (cannot read/delete).
  Payload size caps in SQL limit abuse; volume expected is tiny. If spam ever
  appears, rotate the anon key / add a check constraint on event_type.
- Recording is disclosed on the page ("recorded for Somik").
- Free-tier project pauses after ~1 week of inactivity on Supabase free plan;
  queued events retry, and unpausing is one click in the dashboard. Activity
  from Ayush keeps it awake.
