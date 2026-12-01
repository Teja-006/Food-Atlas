// Smaller gold pins with the rating inside. Unrated places get a small dot.
// "hot" = hovered: slightly bigger with a glow.
export function pinIcon(label, hot = false) {
  if (label === "New") {
    const d = hot ? 14 : 10;
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${d}" height="${d}" viewBox="0 0 10 10">
      <circle cx="5" cy="5" r="4" fill="#8a7a5c" stroke="#ffffff" stroke-width="1.5"/>
    </svg>`;
    return {
      url: "data:image/svg+xml;charset=UTF-8," + encodeURIComponent(svg),
      scaledSize: new window.google.maps.Size(d, d),
      anchor: new window.google.maps.Point(d / 2, d / 2),
    };
  }

  const w = hot ? 36 : 28;
  const h = Math.round(w * 1.25);
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 40 50">
    <defs>
      <filter id="g" x="-60%" y="-60%" width="220%" height="220%">
        <feDropShadow dx="0" dy="0" stdDeviation="${hot ? 3 : 0}" flood-color="#d9b46f" flood-opacity="${hot ? 1 : 0}"/>
      </filter>
    </defs>
    <path filter="url(#g)" d="M20 1C9.5 1 1 9.4 1 19.8 1 33 20 49 20 49s19-16 19-29.2C39 9.4 30.5 1 20 1z"
          fill="${hot ? "#d9b46f" : "#a8814a"}" stroke="#ffffff" stroke-width="2"/>
    <text x="20" y="24" text-anchor="middle" font-family="Manrope, Arial, sans-serif"
          font-weight="700" font-size="13" fill="#ffffff">${label}</text>
  </svg>`;
  return {
    url: "data:image/svg+xml;charset=UTF-8," + encodeURIComponent(svg),
    scaledSize: new window.google.maps.Size(w, h),
    anchor: new window.google.maps.Point(w / 2, h),
  };
}