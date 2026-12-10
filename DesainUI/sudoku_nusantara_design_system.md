---
name: "Sudoku Nusantara Design System"
description: "A crisp, calm, tactile light-mode design system for an Android Sudoku puzzle game inspired by Easybrain's clean paper-and-ink clarity."
---

## Overview

Sudoku Nusantara embodies a calm, focused, and tactile paper-and-ink aesthetic designed for Android mobile play. Inspired by classic logic puzzle apps like Easybrain Sudoku, it pairs an airy off-white canvas with deep charcoal typography, cobalt blue interactive highlights, and warm amber-gold accents reserved strictly for trophies and monthly points. The UI eliminates visual clutter so players can concentrate on numbers, progression, and difficulty mastery.

## Colors

The palette uses a deep cobalt primary (`#004AC6` / `#2563EB`) for active selections, primary CTAs, and player-entered digits, grounded on crisp light-mode paper surfaces (`#FAF8FF` and `#FFFFFF`). Semantic status colors (`gold` for trophies and monthly points, `success` for completed stages, `error` for mistakes) carry meaning only and are never used decoratively.

```yaml
colors:
  gold: "#D97706"
  gold-container: "#FEF3C7"
  on-gold-container: "#92400E"
  success: "#15803D"
  success-container: "#DCFCE7"
  on-success-container: "#14532D"
  light:
    primary: "#004AC6"
    on-primary: "#FFFFFF"
    primary-container: "#2563EB"
    on-primary-container: "#EEEFFF"
    secondary: "#495C95"
    on-secondary: "#FFFFFF"
    secondary-container: "#DBE1FF"
    on-secondary-container: "#182D63"
    tertiary: "#943700"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFDBCD"
    on-tertiary-container: "#581E00"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FAF8FF"
    on-background: "#191B23"
    surface: "#FAF8FF"
    surface-dim: "#D9D9E5"
    surface-bright: "#FAF8FF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F3F3FE"
    surface-container: "#EDEDF9"
    surface-container-high: "#E7E7F3"
    surface-container-highest: "#E1E2ED"
    on-surface: "#191B23"
    surface-variant: "#DFE1F4"
    on-surface-variant: "#434655"
    outline: "#737686"
    outline-variant: "#C3C6D7"
    inverse-surface: "#2E3039"
    inverse-on-surface: "#F0F0FB"
    inverse-primary: "#B4C5FF"
  dark:
    primary: "#B4C5FF"
    on-primary: "#002A78"
    primary-container: "#2563EB"
    on-primary-container: "#EEEFFF"
    secondary: "#B4C5FF"
    on-secondary: "#182D63"
    secondary-container: "#33467E"
    on-secondary-container: "#A4B6F5"
    tertiary: "#FFB596"
    on-tertiary: "#581E00"
    tertiary-container: "#BC4800"
    on-tertiary-container: "#FFEDE6"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#11131B"
    on-background: "#E1E2ED"
    surface: "#11131B"
    surface-dim: "#11131B"
    surface-bright: "#373942"
    surface-container-lowest: "#0C0E16"
    surface-container-low: "#191B23"
    surface-container: "#1D1F27"
    surface-container-high: "#282A32"
    surface-container-highest: "#32343D"
    on-surface: "#E1E2ED"
    surface-variant: "#434655"
    on-surface-variant: "#C3C6D7"
    outline: "#8D90A0"
    outline-variant: "#434655"
    inverse-surface: "#E1E2ED"
    inverse-on-surface: "#2E3039"
    inverse-primary: "#0053DB"
```

## Typography

**Mulish** anchors headlines, level titles, and large Sudoku numerals with geometric clarity and friendly proportions. **Instrument Sans** handles all UI labels, difficulty descriptions, and navigation items for effortless legibility on Android viewports. **Source Code Pro** is used for timers, mistake counters, and tabular score figures. All numeric counters and stage grids use `tabular-nums`.

```yaml
typography:
  display-lg:
    fontFamily: "Mulish"
    fontSize: 40px
    fontWeight: 800
    lineHeight: 46px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Mulish"
    fontSize: 32px
    fontWeight: 800
    lineHeight: 38px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Mulish"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Mulish"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Mulish"
    fontSize: 18px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "Source Code Pro"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
```

## Layout & Spacing

Designed mobile-first for a `390px` Android viewport using a single-column **Fluid Grid** with `20px` horizontal page margins and a strict `4px` / `8px` spacing rhythm. Stage grids use a 5-column CSS Grid (`30` stages per level = `6` clean rows of `5` tiles) with uniform `8px` gaps.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 20px
```

## Elevation & Depth

Hierarchy relies on **tonal layers** (`surface` → `surface-container-lowest` white cards → `surface-container-low` recessed wells) paired with crisp `1px` `outline-variant` hairlines. Primary CTAs and active cards use subtle, low-opacity cobalt-tinted ambient shadows (`0 8px 20px -4px rgba(0, 74, 198, 0.18)`). No glassmorphism or heavy drop shadows.

## Shapes

Friendly, tactile geometry: cards and modals use generous `16px` (`rounded-lg`) or `24px` (`rounded-xl`) corners, while interactive buttons, stage tiles, and difficulty pills use `12px` (`rounded-md`) or `full` pill radii.

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel crisp and immediate, matching the tactile snap of placing a number on a puzzle board. Button presses and tile taps settle in `100ms`, while bottom sheets and modal transitions decelerate smoothly over `220ms`. Respect `prefers-reduced-motion` and animate only `transform`, `opacity`, and color.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

All user-facing copy is in natural, friendly **Bahasa Indonesia** using sentence case for labels and title case for primary screen headings:
- **Tone:** Calm, encouraging, and clear (e.g., *"Lanjutkan Stage 14"*, *"Poin Bulan Ini"*).
- **Terminology:** Consistent game terms across all screens: *Tingkat Kesulitan* (or *Difficulty* where natural, e.g. *Mudah, Sedang, Sulit, Ahli*), *Level*, *Stage* (1–30 per level), *Piala*, *Poin Bulan Ini*.
- **Actions:** Verb-first CTAs (*"Main Sekarang"*, *"Lanjutkan Permainan"*, *"Pilih Kesulitan"*).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
