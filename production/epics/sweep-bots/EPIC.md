# Epic: Sweep Bots! MVP

> **Source**: `design/game-brief.md` (workflow: minimal — no GDDs or ADRs)
> **Status**: Ready

## Goal

Steer your own customized robot vacuum through messy-room mazes, slurp up colour-matched mess for sparkly combos, dodge the cat, and recharge at the dock.

## Scope (brief MVP list)

1. Grid steering: swipe or joystick, glide along tiles, auto-bump turn on walls
2. Coloured mess pickup with combo meter; each colour has a distinct shape; slurp pitch rises with combo
3. Battery, dock recharge, and one wandering pet hazard
4. Super Wheels and Dual Brushes power-ups (timed, ring countdown, config-driven)
5. Data-driven `.tres` levels, stars and scoring: 3 Kitchen layouts
6. Garage: swatch colour picker, a few paint patterns, local save
7. Original placeholder sound set

## Order

Follows the brief's Build order: steering + pickup + combos → power-ups → battery/dock/pet → levels & stars → Garage & save → sound.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Grid steering with auto-bump | Logic | Complete | N/A (minimal) |
| 002 | Coloured mess pickup and combo meter | Logic | Complete | N/A (minimal) |
| 003 | Super Wheels and Dual Brushes power-ups | Logic | Complete | N/A (minimal) |
| 004 | Battery, dock recharge, and pet hazard | Logic | Complete | N/A (minimal) |
| 005 | Data-driven levels, stars and scoring | Integration | Complete | N/A (minimal) |
| 006 | Garage paint and local save | UI | Complete | N/A (minimal) |
| 007 | Original placeholder sound set | Visual/Feel | Complete | N/A (minimal) |
| 008 | Art pipeline and toy sprites | Visual/Feel | Complete | N/A (minimal) |
| 009 | Kitchen room look | Visual/Feel | Complete | N/A (minimal) |
| 010 | In-level HUD pills | UI | Complete | N/A (minimal) |
| 011 | Feel pass — expressions, pops and bursts | Visual/Feel | Complete | N/A (minimal) |
| 012 | Menus and level-end reward sequence | UI | Complete | N/A (minimal) |
| 013 | Steering pad | UI | Complete | N/A (minimal) |
| 014 | Open-plan Kitchen (6 levels) | Config/Data | Complete | N/A (minimal) |
| 015 | Rooms and unlocks | Integration | Complete | N/A (minimal) |
| 016 | Doors and switches | Logic | Complete | N/A (minimal) |
| 017 | Socks and spills | Logic | Complete | N/A (minimal) |
| 018 | Living Room (look, dog, 6 levels) | Visual/Feel | Complete | N/A (minimal) |
| 019 | Kids' Room (look and 6 levels) | Visual/Feel | Complete | N/A (minimal) |
| 020 | Lobby music | Integration | Complete | N/A (minimal) |
| 021 | Android release for Google Play | Integration | Ready | N/A (minimal) |

Stories 013–019 are Phase 2 (owner change 2026-11-05, see the brief).
Story 020 is playtest feedback (owner, 2026-11-22), the first story in Production.
