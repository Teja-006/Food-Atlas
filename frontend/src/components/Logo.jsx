export default function Logo({ size = 34 }) {
  return (
    <img
      src="/logo-transparent.png"
      alt="Food Atlas"
      style={{
        height: size,
        width: "auto",
        objectFit: "contain",
        display: "block",
      }}
    />
  );
}