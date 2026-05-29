---
name: Radiant Horizon
colors:
  surface: '#faf8ff'
  surface-dim: '#d2d9f4'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3ff'
  surface-container: '#eaedff'
  surface-container-high: '#e2e7ff'
  surface-container-highest: '#dae2fd'
  on-surface: '#131b2e'
  on-surface-variant: '#534434'
  inverse-surface: '#283044'
  inverse-on-surface: '#eef0ff'
  outline: '#867461'
  outline-variant: '#d8c3ad'
  surface-tint: '#855300'
  primary: '#855300'
  on-primary: '#ffffff'
  primary-container: '#f59e0b'
  on-primary-container: '#613b00'
  inverse-primary: '#ffb95f'
  secondary: '#006686'
  on-secondary: '#ffffff'
  secondary-container: '#7ed4fd'
  on-secondary-container: '#005b78'
  tertiary: '#605f53'
  on-tertiary: '#ffffff'
  tertiary-container: '#b4b1a3'
  on-tertiary-container: '#454439'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffddb8'
  primary-fixed-dim: '#ffb95f'
  on-primary-fixed: '#2a1700'
  on-primary-fixed-variant: '#653e00'
  secondary-fixed: '#c0e8ff'
  secondary-fixed-dim: '#7bd1fa'
  on-secondary-fixed: '#001e2b'
  on-secondary-fixed-variant: '#004d66'
  tertiary-fixed: '#e6e3d3'
  tertiary-fixed-dim: '#cac7b8'
  on-tertiary-fixed: '#1c1c13'
  on-tertiary-fixed-variant: '#48473c'
  background: '#faf8ff'
  on-background: '#131b2e'
  surface-variant: '#dae2fd'
typography:
  display-lg:
    fontFamily: Hanken Grotesk
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Hanken Grotesk
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 42px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Hanken Grotesk
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
  headline-md:
    fontFamily: Hanken Grotesk
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Hanken Grotesk
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Hanken Grotesk
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Hanken Grotesk
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Hanken Grotesk
    fontSize: 12px
    fontWeight: '600'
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
  base: 8px
  xs: 4px
  sm: 12px
  md: 24px
  lg: 40px
  xl: 64px
  gutter: 16px
  margin-mobile: 20px
  margin-desktop: 120px
---

## Brand & Style

This design system captures the essence of a perfect sunny afternoon—bright, clear, and full of possibility. Inspired by the clean, fluid aesthetics of HarmonyOS 6, the style prioritizes "Optimistic Utility." It combines the airiness of a high-altitude sky with the warmth of direct sunlight.

The visual language employs **Modern Glassmorphism** and **Soft Minimalism**. Elements feel like polished crystalline layers floating over a warm, misty atmosphere. Transitions should feel liquid and effortless, evoking a sense of calm spontaneity for users deciding "where to go later." The target audience appreciates premium, clutter-free interfaces that feel both technologically advanced and emotionally welcoming.

## Colors

The palette is anchored by the tension between cool sky tones and warm solar accents.

- **Primary (Sunny Gold):** Used sparingly for high-intent actions, active states, and critical brand moments. It represents the sun itself.
- **Secondary (Sky Blue):** Used for interactive elements that are secondary to the main flow, providing a calm, legible contrast to the gold.
- **Background (Misty Sunlight):** The base layer uses a very faint warm cream (#FFFBEB) to prevent "monitor fatigue" and simulate natural light.
- **Surface:** Components utilize a vertical linear gradient from a crisp Sky Blue (#E0F2FE) to pure White (#FFFFFF), often with a backdrop blur effect to simulate frosted glass.
- **Neutrals:** Deep slate blues are used for typography instead of pure black to maintain the "open air" feel.

## Typography

The design system uses **Hanken Grotesk** exclusively to achieve a modern, geometric, yet highly legible look. 

- **Display & Headlines:** Use tighter letter spacing and heavier weights to create strong visual anchors.
- **Body Text:** Set with generous line height to enhance the "airy" feel of the interface.
- **Hierarchy:** Use weight (Medium to SemiBold) rather than color shifts to denote importance, keeping the slate-blue neutral tone consistent across most text for a premium feel.

## Layout & Spacing

This design system follows a **Fluid Layered Grid** model. It relies on generous white space (negative space) to simulate the vastness of a clear sky.

- **Grid:** A 12-column grid for desktop and a 4-column grid for mobile.
- **Rhythm:** An 8px base unit governs all dimensions.
- **Safe Zones:** High-level containers should use 'lg' or 'xl' padding to ensure content never feels cramped. 
- **Reflow:** On mobile, cards expand to full-width minus margins, while on desktop, they cluster into organic, masonry-style groups to suggest a "cloud-like" arrangement.

## Elevation & Depth

Depth is communicated through **Optical Translucency** rather than traditional heavy shadows.

- **Tier 1 (Surface):** The background layer, a soft warm mist.
- **Tier 2 (Glass Cards):** Semi-transparent white surfaces with a `20px` backdrop blur and a fine `1px` white inner border (highlight). These have a very soft, diffused shadow tinted with the secondary sky blue (#7DD3FC) at 10% opacity.
- **Tier 3 (Interactive):** Buttons and active chips. These use a slightly more pronounced "Solar Glow"—a shadow tinted with the primary amber (#F59E0B) at 20% opacity to make them appear as if they are emitting light.

## Shapes

The shape language is defined by **Complete Circularity**. 

Following the `ROUND_FULL` philosophy, all buttons, input fields, and tags are pill-shaped. Larger containers and cards use an extremely generous radius (minimum 32px) to mimic the smooth, organic feel of pebbles polished by water or the soft curves of a summer cloud. This lack of sharp corners removes visual tension and reinforces the optimistic, friendly brand personality.

## Components

- **Buttons:** Primary buttons are pill-shaped, filled with a Sunny Gold gradient. Secondary buttons use the "Glass" effect with a Sky Blue text label.
- **Cards:** Use "Glassmorphism." A blurred background with a 1px solid white stroke. Content inside should have ample padding (24px+).
- **Input Fields:** Completely rounded (pill) with a subtle #E0F2FE fill. On focus, the border glows with a soft Primary Amber light.
- **Chips/Tags:** Small pill shapes. Active tags use the Primary color; inactive tags use a semi-transparent version of the Secondary Sky Blue.
- **Lists:** Items are separated by "Air Spacing" (12px gaps) rather than divider lines, appearing as floating pill-shaped modules.
- **Bottom Navigation:** A floating glass dock with a heavy backdrop blur, using the Primary Gold for the active icon indicator.