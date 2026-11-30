// The Food Atlas logo: the wordmark only, in the site's serif type and gold accent.
export default function Logo({ size = 34 }) {
  return (
    <span
      className="brand-logo"
      style={{
        fontFamily: "Fraunces, Georgia, serif",
        fontWeight: 700,
        fontSize: size * 0.62,
        lineHeight: 1,
        letterSpacing: "-0.01em",
        whiteSpace: "nowrap",
        color: "var(--ink)",
      }}
    >
      Food <span style={{ color: "var(--accent)" }}>Atlas</span>
    </span>
  );
}