import { useEffect, useRef, useState } from "react";

const RADIUS = 260; // px, how far images swing out to the sides
const CARD_HEIGHT_VH = 90; // scroll distance (in vh) per image in the loop

export default function ImageCarousel3D({ images }) {
  const wrapRef = useRef(null);
  const [progress, setProgress] = useState(0);
  const [reduced, setReduced] = useState(false);

  useEffect(() => {
    setReduced(window.matchMedia("(prefers-reduced-motion: reduce)").matches);
  }, []);

  useEffect(() => {
    if (reduced || !images || images.length < 2) return undefined;
    const el = wrapRef.current;
    if (!el) return undefined;

    let raf = null;
    function onScroll() {
      if (raf) return;
      raf = requestAnimationFrame(() => {
        raf = null;
        const rect = el.getBoundingClientRect();
        const total = rect.height - window.innerHeight;
        if (total <= 0) return;
        const scrolled = Math.min(Math.max(-rect.top, 0), total);
        setProgress(scrolled / total);
      });
    }
    window.addEventListener("scroll", onScroll, { passive: true });
    onScroll();
    return () => {
      window.removeEventListener("scroll", onScroll);
      if (raf) cancelAnimationFrame(raf);
    };
  }, [images, reduced]);

  if (!images || images.length === 0) return null;

  if (images.length === 1 || reduced) {
    // One photo, or motion is reduced: a plain, calm strip instead of the 3D loop.
    return (
      <div className="gallery-simple">
        {images.map((src, i) => (
          <img key={src + i} src={src} alt="" loading="lazy" />
        ))}
      </div>
    );
  }

  const n = images.length;

  return (
    <div
      className="carousel3d-wrap"
      ref={wrapRef}
      style={{ height: `${Math.max(180, n * CARD_HEIGHT_VH)}vh` }}
    >
      <div className="carousel3d-sticky">
        <div className="carousel3d-stage">
          {images.map((src, i) => {
            // Each image's position in the loop, 0 = dead centre/front, wrapping seamlessly.
            const offset = ((i / n - progress) % 1 + 1) % 1;
            const rad = offset * Math.PI * 2;
            const x = Math.sin(rad) * RADIUS;
            const z = Math.cos(rad) * RADIUS - RADIUS;
            const depth = (z + RADIUS) / RADIUS; // 0 (far/back) .. 1 (front/near)
            const scale = 0.68 + 0.32 * depth;
            const opacity = 0.3 + 0.7 * depth;

            return (
              <div
                key={src + i}
                className="carousel3d-item"
                style={{
                  transform: `translate(-50%,-50%) translate3d(${x}px,0,${z}px) scale(${scale})`,
                  opacity,
                  zIndex: Math.round(depth * 100),
                }}
              >
                <img src={src} alt="" loading="lazy" />
              </div>
            );
          })}
        </div>
        <p className="carousel3d-hint muted small">Scroll to look around</p>
      </div>
    </div>
  );
}