import { PRODUCT_NAME } from "@openbot/contracts/product-name";
import { createEffect, createSignal, flush, onCleanup } from "solid-js";
import { APP_LOGO_SIZE } from "./app-logo-shape";

export type AppLogoAnimation = "none" | "blink" | "look-around" | "surprised";
export type AppLogoVariant = "production" | "dev" | "preview";

export interface AppLogoProps {
  variant: AppLogoVariant;
  animation?: AppLogoAnimation;
  interactive?: boolean;
  pointerArea?: HTMLElement | undefined;
  class?: string;
}

const EYE_RANGE = { x: 2.4, y: 1.8 };
const AREA_EYE_RANGE = { x: 9, y: 7 };
// RASTRO: CentralDark@cf9bd4e, BrandMark + forja-shared.css + native-shell.css.
// Moldura 38 px, raio 11 px, glifo 29 px. O SVG interno conserva o viewBox original.
const FRAME_STROKE = APP_LOGO_SIZE / 38;
const FRAME_RADIUS = (APP_LOGO_SIZE * 11) / 38;
const GLYPH_SIZE = (APP_LOGO_SIZE * 29) / 38;
const GLYPH_INSET = (APP_LOGO_SIZE - GLYPH_SIZE) / 2;
const OBSERVING_EYE_GAZE = 0.8;
// Anel original do BrandMark (4.1); o delta de foco do ObservingEye e 0.25.
const OBSERVING_EYE_RESTING_PUPIL = 4.1;
const OBSERVING_EYE_FOCUSED_PUPIL = 3.85;

export function AppLogo(props: AppLogoProps) {
  const [clickReaction, setClickReaction] = createSignal(false);
  const [easterEgg, setEasterEgg] = createSignal(false);
  const [blinking, setBlinking] = createSignal(false);
  const [gaze, setGaze] = createSignal(0);
  const [focused, setFocused] = createSignal(false);
  const className = () => ["app-logo", props.class].filter(Boolean).join(" ");
  const animation = () => props.animation ?? "none";
  let clickReactionTimer: number | undefined;
  let easterEggTimer: number | undefined;
  let logoElement: SVGSVGElement | undefined;
  let rapidClicks: number[] = [];

  function shouldReduceMotion(): boolean {
    return window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;
  }

  function setEyePosition(x: number, y: number): void {
    const range = props.pointerArea ? AREA_EYE_RANGE : EYE_RANGE;
    logoElement?.style.setProperty("--app-logo-eye-x", `${x * range.x}%`);
    logoElement?.style.setProperty("--app-logo-eye-y", `${y * range.y}%`);
  }

  function resetEyePosition(): void {
    setEyePosition(0, 0);
  }

  function lookAt(event: PointerEvent, area: Element): void {
    if (!props.interactive || shouldReduceMotion()) return;
    if (event.pointerType && event.pointerType !== "mouse") return;
    const logo = logoElement?.getBoundingClientRect();
    if (!logo) return;
    const bounds = area.getBoundingClientRect();
    const centerX = logo.left + logo.width / 2;
    const centerY = logo.top + logo.height / 2;
    const reachX = Math.max(centerX - bounds.left, bounds.right - centerX);
    const reachY = Math.max(centerY - bounds.top, bounds.bottom - centerY);
    const x = Math.max(-1, Math.min(1, (event.clientX - centerX) / reachX));
    const y = Math.max(-1, Math.min(1, (event.clientY - centerY) / reachY));
    setEyePosition(x, y);
  }

  function handlePointerMove(event: PointerEvent): void {
    if (!props.pointerArea && logoElement) lookAt(event, logoElement);
  }

  function handlePointerLeave(): void {
    if (!props.pointerArea) resetEyePosition();
  }

  function triggerClickReaction(): void {
    if (!props.interactive || shouldReduceMotion()) return;
    window.clearTimeout(clickReactionTimer);
    flush(() => setClickReaction(false));
    void logoElement?.getBoundingClientRect();
    flush(() => setClickReaction(true));
    clickReactionTimer = window.setTimeout(() => setClickReaction(false), 360);
  }

  function registerRapidClick(): void {
    if (!props.interactive || shouldReduceMotion()) return;
    const now = performance.now();
    rapidClicks = [...rapidClicks.filter((time) => now - time < 900), now];
    if (rapidClicks.length < 5) return;

    rapidClicks = [];
    window.clearTimeout(easterEggTimer);
    flush(() => setEasterEgg(false));
    void logoElement?.getBoundingClientRect();
    flush(() => setEasterEgg(true));
    easterEggTimer = window.setTimeout(() => setEasterEgg(false), 1200);
  }

  function handleClick(): void {
    triggerClickReaction();
    registerRapidClick();
  }

  function handleKeyDown(event: KeyboardEvent): void {
    if (event.key !== "Enter" && event.key !== " ") return;
    event.preventDefault();
    triggerClickReaction();
  }

  createEffect(
    () => props.pointerArea,
    (area) => {
      if (!area) return;
      const handleAreaPointerMove = (event: PointerEvent) => lookAt(event, area);
      const handleAreaClick = (event: MouseEvent) => {
        if (event.target instanceof Node && logoElement?.contains(event.target)) return;
        handleClick();
      };
      area.addEventListener("pointermove", handleAreaPointerMove);
      area.addEventListener("pointerleave", resetEyePosition);
      area.addEventListener("click", handleAreaClick);
      return () => {
        area.removeEventListener("pointermove", handleAreaPointerMove);
        area.removeEventListener("pointerleave", resetEyePosition);
        area.removeEventListener("click", handleAreaClick);
      };
    },
  );

  createEffect(
    () => animation() === "blink",
    (observes) => {
      if (!observes) return;
      const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
      let blinkTimer: number | undefined;
      let openTimer: number | undefined;
      let gazeTimer: number | undefined;
      let focusTimer: number | undefined;
      let returnTimer: number | undefined;
      const clearMotionTimers = () => {
        window.clearTimeout(blinkTimer);
        window.clearTimeout(openTimer);
        window.clearTimeout(gazeTimer);
        window.clearTimeout(focusTimer);
        window.clearTimeout(returnTimer);
      };
      const scheduleBlink = () => {
        blinkTimer = window.setTimeout(
          () => {
            setBlinking(true);
            openTimer = window.setTimeout(() => {
              setBlinking(false);
              scheduleBlink();
            }, 180);
          },
          4_500 + Math.random() * 6_500,
        );
      };
      const scheduleGaze = () => {
        gazeTimer = window.setTimeout(
          () => {
            setFocused(false);
            setGaze(Math.random() < 0.5 ? -OBSERVING_EYE_GAZE : OBSERVING_EYE_GAZE);
            focusTimer = window.setTimeout(() => setFocused(true), 800);
            returnTimer = window.setTimeout(() => setGaze(0), 1_400 + Math.random() * 800);
            scheduleGaze();
          },
          3_000 + Math.random() * 5_000,
        );
      };
      const updateMotion = () => {
        clearMotionTimers();
        setFocused(false);
        setBlinking(false);
        setGaze(0);
        if (!motion.matches) {
          scheduleBlink();
          scheduleGaze();
        }
      };
      updateMotion();
      motion.addEventListener("change", updateMotion);
      return () => {
        motion.removeEventListener("change", updateMotion);
        clearMotionTimers();
        setFocused(false);
        setBlinking(false);
        setGaze(0);
      };
    },
  );

  onCleanup(() => {
    globalThis.clearTimeout(clickReactionTimer);
    globalThis.clearTimeout(easterEggTimer);
  });

  return (
    <svg
      ref={(element) => (logoElement = element)}
      class={className()}
      data-animation={animation()}
      data-blink={blinking() ? "" : undefined}
      data-click-reaction={clickReaction() ? "wink" : undefined}
      data-easter-egg={easterEgg() ? "party" : undefined}
      data-interactive={props.interactive ? "true" : undefined}
      data-variant={props.variant}
      style={{ "--app-logo-auto-eye-x": `${gaze()}px` }}
      viewBox={`0 0 ${APP_LOGO_SIZE} ${APP_LOGO_SIZE}`}
      aria-hidden={props.interactive ? undefined : "true"}
      aria-label={props.interactive ? `Animate ${PRODUCT_NAME} logo` : undefined}
      role={props.interactive ? "button" : undefined}
      tabindex={props.interactive ? 0 : undefined}
      onClick={handleClick}
      onKeyDown={handleKeyDown}
      onPointerLeave={handlePointerLeave}
      onPointerMove={handlePointerMove}
    >
      <rect
        class="app-logo-background"
        x={FRAME_STROKE / 2}
        y={FRAME_STROKE / 2}
        width={APP_LOGO_SIZE - FRAME_STROKE}
        height={APP_LOGO_SIZE - FRAME_STROKE}
        rx={FRAME_RADIUS - FRAME_STROKE / 2}
        ry={FRAME_RADIUS - FRAME_STROKE / 2}
        stroke-width={FRAME_STROKE}
      />
      {/* Orbitas decorativas do ObservingEye, independentes da geometria da marca. */}
      <circle class="app-logo-orbit app-logo-orbit-one" cx="120" cy="120" r="108" />
      <circle class="app-logo-orbit app-logo-orbit-two" cx="120" cy="120" r="78" />
      <svg
        class="app-logo-glyph"
        x={GLYPH_INSET}
        y={GLYPH_INSET}
        width={GLYPH_SIZE}
        height={GLYPH_SIZE}
        viewBox="0 0 32 32"
        overflow="visible"
        aria-hidden="true"
      >
        {/* Geometria original do BrandMark do Harness: reticulo fixo, palpebra e anel. */}
        <g class="app-logo-reticle" stroke-width="1.2">
          <circle cx="16" cy="16" r="11.8" />
          <path class="app-logo-compass" d="M16 1.8V6M16 26V30.2M1.8 16H6M26 16H30.2" />
        </g>
        <g class="app-logo-eye-motion">
          <path class="app-logo-eye" d="M5.2 16c5.7-7 15.9-7 21.6 0-5.7 7-15.9 7-21.6 0Z" />
          <g class="app-logo-pupil-motion">
            <circle
              class="app-logo-pupil"
              cx="16"
              cy="16"
              r={focused() ? OBSERVING_EYE_FOCUSED_PUPIL : OBSERVING_EYE_RESTING_PUPIL}
            />
            <circle class="app-logo-pupil-center" cx="16" cy="16" r="1.65" />
          </g>
        </g>
      </svg>
    </svg>
  );
}
