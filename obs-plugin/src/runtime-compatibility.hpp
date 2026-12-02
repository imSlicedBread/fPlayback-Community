// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include <optional>

namespace playback_runtime {
struct Version {
  int major, minor, patch;
  constexpr bool operator==(const Version &) const = default;
};

inline constexpr Version cefObs32{127, 145, 7};
inline constexpr Version cefObs33Initial{150, 0, 20};
inline constexpr Version cefObs33Updated{150, 0, 30};

constexpr std::optional<Version> expectedCef(bool obs33, Version obs) {
  if (!obs33 && obs == Version{32, 2, 2}) return cefObs32;
  if (obs33 && (obs == Version{33, 0, 0} || obs == Version{33, 0, 1})) return cefObs33Initial;
  if (obs33 && (obs == Version{33, 0, 2} || obs == Version{33, 0, 3})) return cefObs33Updated;
  return std::nullopt;
}

constexpr bool supportedCef(bool obs33, Version cef) {
  return obs33 ? cef == cefObs33Initial || cef == cefObs33Updated : cef == cefObs32;
}
}
