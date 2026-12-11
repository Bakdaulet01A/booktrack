# Team — BookTrack

> Preliminary. The final project is pair work; the partner has not been assigned yet. Owners marked `_TBD_` are filled in when the pair is formed and agreed in writing here.

## Members

| Name | GitHub | Role |
|---|---|---|
| Bakdaulet Absatarov | Bakdaulet01A | member |
| _TBD (partner)_ | _TBD_ | member |

## Owners (preliminary)

| Area | Owner | Reviewer | Demos |
|---|---|---|---|
| `features/auth` | _TBD_ | _TBD_ | _TBD_ |
| `features/catalogue` | _TBD_ | _TBD_ | _TBD_ |
| `features/library` | _TBD_ | _TBD_ | _TBD_ |
| `features/profile` | _TBD_ | _TBD_ | _TBD_ |
| `core/` (API client, exceptions, storage, widgets) | _TBD_ | _TBD_ | — |
| Tests infrastructure, fakes | _TBD_ | _TBD_ | — |
| Release (signing, env, icon, splash, CHANGELOG) | _TBD_ | _TBD_ | — |

Rule: each feature has exactly one owner; every pull request is reviewed by the other person; neither name below 35 % in `git shortlog -sn`.

## Backends

| Purpose | Service | Base URL |
|---|---|---|
| Catalogue (public) | Open Library | `https://openlibrary.org` (covers: `https://covers.openlibrary.org`) |
| Collection (CRUD) | MockAPI.io, resource `entries` | `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1` → `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/entries` |
| Auth | DummyJSON | `https://dummyjson.com` |

The MockAPI project is shared with Lab 2 (resource `trips`); BookTrack uses only `entries`. Checked in Postman on 2026-12-11 — see `docs/api-tests.md`.

## Workflow

- Branch per change, pull request into `main`, review by the partner before merge.
- No direct commits to `main` after the skeleton.

## git shortlog -sn

_Filled in for the final release._
