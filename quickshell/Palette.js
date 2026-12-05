.pragma library

function channel(value) {
  return value <= 0.04045
    ? value / 12.92
    : Math.pow((value + 0.055) / 1.055, 2.4)
}

function luminance(color) {
  return 0.2126 * channel(color.r)
    + 0.7152 * channel(color.g)
    + 0.0722 * channel(color.b)
}

function isDark(color) {
  return luminance(color) < 0.5
}

function asColor(value) {
  if (value && typeof value === "object") return value
  var text = String(value || "").trim()
  if (text.charAt(0) === "#") {
    var hex = text.substring(1)
    if (hex.length === 3) {
      hex = hex.charAt(0) + hex.charAt(0)
        + hex.charAt(1) + hex.charAt(1)
        + hex.charAt(2) + hex.charAt(2)
    }
    if (hex.length === 8) hex = hex.substring(0, 6)
    if (hex.length === 6) {
      return Qt.rgba(
        parseInt(hex.substring(0, 2), 16) / 255,
        parseInt(hex.substring(2, 4), 16) / 255,
        parseInt(hex.substring(4, 6), 16) / 255,
        1)
    }
  }
  return Qt.rgba(0, 0, 0, 1)
}

function mix(a, b, ratio) {
  var t = Math.max(0, Math.min(1, ratio))
  var ca = asColor(a)
  var cb = asColor(b)
  return Qt.rgba(
    ca.r * (1 - t) + cb.r * t,
    ca.g * (1 - t) + cb.g * t,
    ca.b * (1 - t) + cb.b * t,
    1)
}

// Neumorphism needs one mid-tone surface, a darker shadow and a lighter
// highlight. Both are derived from the active Omarchy popup colour so the
// panel keeps following the theme.
function surface(canvas) {
  return isDark(canvas)
    ? mix(canvas, "#ffffff", 0.15)
    : mix(canvas, "#000000", 0.035)
}

function shadow(surfaceColor, dark) {
  return dark
    ? mix(surfaceColor, "#000000", 0.62)
    : mix(surfaceColor, "#000000", 0.16)
}

function highlight(surfaceColor, dark) {
  return dark
    ? mix(surfaceColor, "#ffffff", 0.18)
    : mix(surfaceColor, "#ffffff", 0.72)
}

function insetSurface(surfaceColor, dark) {
  return dark
    ? mix(surfaceColor, "#000000", 0.2)
    : mix(surfaceColor, "#000000", 0.05)
}

function muted(ink, surfaceColor) {
  return mix(ink, surfaceColor, 0.32)
}

function accentInk(accent) {
  return luminance(accent) > 0.18
    ? mix(accent, "#000000", 0.84)
    : "#ffffff"
}
