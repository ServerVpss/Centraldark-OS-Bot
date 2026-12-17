import { AppLogo } from "@openbot/brand";
import { render } from "@solidjs/testing-library";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

describe("AppLogo ObservingEye motion", () => {
  const media = {
    matches: false,
    addEventListener: vi.fn(),
    removeEventListener: vi.fn(),
  };

  beforeEach(() => {
    vi.useFakeTimers();
    media.addEventListener.mockClear();
    media.removeEventListener.mockClear();
    vi.stubGlobal(
      "matchMedia",
      vi.fn(() => media),
    );
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    vi.useRealTimers();
  });

  it("cleans the original eye timers and motion listener on unmount", () => {
    const clearTimeout = vi.spyOn(window, "clearTimeout");
    const { unmount } = render(() => <AppLogo variant="production" animation="blink" />);

    expect(media.addEventListener).toHaveBeenCalledWith("change", expect.any(Function));
    unmount();

    expect(media.removeEventListener).toHaveBeenCalledWith("change", expect.any(Function));
    expect(clearTimeout).toHaveBeenCalled();
  });
});
