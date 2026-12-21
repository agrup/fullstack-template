# Logging (structlog)

- Get loggers with `structlog.get_logger()`; never `print`.
- Never log **and** raise the same error. Log where the exception is handled.
- Bind context with `.bind()` / contextvars: `request_id`, `user_uid`, resource ids.
  A middleware binds `request_id` once per request.
- Log events with key-value fields, not formatted strings:
  `logger.info("item_created", item_id=item.id)`.
- Levels:
  - `debug`: internal details, off in production.
  - `info`: expected events (item created, job finished).
  - `warning`: unexpected but handled.
  - `error`: real failures that abort an operation (use `logger.exception` inside `except`).
- No "starting function" logs; log **what happened**, with context.
- No per-row logging in loops; log a summary or batch progress.
- Never log tokens, secrets, full request bodies or personal data.
- Console renderer locally; JSON in stage/production (Cloud Logging parses it). Level from
  `LOG_LEVEL`.

## Checklist

- Does it describe a real event?
- Is the level right?
- Does it carry request/user context?
- Would it help diagnose an incident?
