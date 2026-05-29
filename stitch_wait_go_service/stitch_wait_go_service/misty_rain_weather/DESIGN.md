---
name: Misty rain weather (雨天状态)
colors:
  surface: '#f7f9fb'
  surface-dim: '#d8dadc'
  surface-bright: '#f7f9fb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f6'
  surface-container: '#eceef0'
  surface-container-high: '#e6e8ea'
  surface-container-highest: '#e0e3e5'
  on-surface: '#191c1e'
  on-surface-variant: '#454650'
  inverse-surface: '#2d3133'
  inverse-on-surface: '#eff1f3'
  outline: '#767681'
  outline-variant: '#c6c5d2'
  surface-tint: '#4b5a9c'
  primary: '#4b5a9c'
  on-primary: '#ffffff'
  primary-container: '#a5b4fc'
  on-primary-container: '#354484'
  inverse-primary: '#b8c4ff'
  secondary: '#735c00'
  on-secondary: '#ffffff'
  secondary-container: '#fcd34d'
  on-secondary-container: '#725b00'
  tertiary: '#575e72'
  on-tertiary: '#ffffff'
  tertiary-container: '#b0b7ce'
  on-tertiary-container: '#41485b'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dde1ff'
  primary-fixed-dim: '#b8c4ff'
  on-primary-fixed: '#001354'
  on-primary-fixed-variant: '#334282'
  secondary-fixed: '#ffe086'
  secondary-fixed-dim: '#eac33e'
  on-secondary-fixed: '#231b00'
  on-secondary-fixed-variant: '#574500'
  tertiary-fixed: '#dbe2fa'
  tertiary-fixed-dim: '#bfc6dd'
  on-tertiary-fixed: '#141b2c'
  on-tertiary-fixed-variant: '#3f4759'
  background: '#f7f9fb'
  on-background: '#191c1e'
  surface-variant: '#e0e3e5'
typography:
  display-lg:
    fontFamily: Hanken Grotesk
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Hanken Grotesk
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-lg-mobile:
    fontFamily: Hanken Grotesk
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  title-md:
    fontFamily: Hanken Grotesk
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Hanken Grotesk
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Hanken Grotesk
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Hanken Grotesk
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  unit: 4px
  container-padding: 24px
  stack-gap: 16px
  card-gutter: 12px
  section-margin: 32px
---

## Brand & Style

The design system is engineered for a lightweight, modular Atomic Service environment. It prioritizes the "Misty Rain" aesthetic—a state of calm, clarity, and ethereal focus. The brand personality is quiet yet helpful, acting as a gentle companion for spontaneous planning.

The visual style is a fusion of **Glassmorphism** and **Minimalism**. By utilizing high-diffusion background blurs and translucent layering, the UI mimics the appearance of rain-slicked glass. The goal is to evoke an emotional response of serenity and "breathable" digital space, removing the friction of complex navigation through plenty of whitespace and soft, organic transitions.

## Colors

The palette is derived from the atmospheric tones of a drizzly afternoon. 
- **Primary (Rain Mist Blue):** Used for primary actions and key brand moments. It represents the sky and water.
- **Secondary (Warm Yellow):** An intentional "sunlight through clouds" accent reserved exclusively for "suitable for departure" states and success indicators.
- **Surface & Backgrounds:** We use a spectrum of Light Gray Blue and Pure White to create depth without relying on heavy borders. 

All surfaces should maintain high translucency (60-80% opacity) when layered over background imagery to maintain the misty effect.

## Typography

This design system utilizes **Hanken Grotesk** to mirror the clean, modern precision of HarmonyOS. The typographic hierarchy is designed to be highly legible against translucent backgrounds. 

Headlines use a tighter letter-spacing and heavier weights to anchor the layout, while body text remains airy and open. For "Atomic Service" cards, prioritize `title-md` for quick scanning. Labels should be used in all-caps only when indicating status (e.g., "NOW") to maintain a formal yet accessible tone.

## Layout & Spacing

The layout follows a **Fixed Grid** model optimized for card-based modules. Each "Atomic Service" unit is treated as a self-contained container. 

- **Grid:** A 12-column grid is used for desktop previews, while a 4-column grid is standard for the mobile service card.
- **Rhythm:** An 8px base unit drives all spacing. However, consistent 24px "Safe Margins" are required around the primary container to ensure the content feels "floating" within the mist.
- **Reflow:** On mobile, all cards stack vertically with a 16px gap. On tablet/desktop, cards reflow into a masonry-style arrangement to maximize information density while maintaining whitespace.

## Elevation & Depth

Hierarchy is achieved through **Glassmorphism** and **Ambient Shadows** rather than solid color fills. 

1.  **Base Layer:** Solid `#F8FAFC` or a subtle rainy-texture background.
2.  **Surface Layer (Cards):** Pure white with 70% opacity, featuring a `backdrop-filter: blur(20px)`.
3.  **Elevation Shadows:** Shadows are extremely diffused (e.g., `box-shadow: 0 12px 40px rgba(165, 180, 252, 0.1)`). We use a blue-tinted shadow rather than black to keep the "misty" look clean.
4.  **Stroke:** Use 1px semi-transparent white borders on the top and left edges of cards to simulate light catching on a wet surface (inner-glass glow).

## Shapes

The design system embraces ultra-rounded geometry to evoke a friendly and modern feel. 
- **Primary Containers:** 24px to 32px corner radius is mandatory for all main service cards.
- **Buttons & Chips:** Use fully pill-shaped (rounded-full) geometry to provide a tactile contrast against the softer cards.
- **Selection States:** Use a "squircle" influence where possible to soften the transition between edges.

## Components

### Cards
The core unit. Must feature the 20px backdrop blur and a subtle 1px border (`#FFFFFF` at 20% opacity). Card content should have 20px internal padding.

### Buttons
Primary buttons use a gradient fill of `primary_color_hex` to `tertiary_color_hex`. Secondary buttons should be glass-based with a thin outline. Use `rounded-full` for all action triggers.

### Chips
Used for filtering locations (e.g., "Cafe," "Park"). These are small, pill-shaped, and use a light blue-gray tint. When active, they switch to the Rain Mist Blue with white text.

### Input Fields
Minimalist line-based or soft-filled containers. Focus states are indicated by a 2px glow in the primary color, mimicking a soft neon light in the rain.

### Icons
Use **Minimalist Line Icons** with a 2px stroke width. Icons should be monochrome (using the primary color) except for the "Suitable for Departure" icon, which adopts the Warm Yellow accent.

### Progress & Status
Use organic, soft-loading animations. For the "Where to go later" countdown, use a circular stroke that fills with a gradient, representing the clearing weather or approaching time.