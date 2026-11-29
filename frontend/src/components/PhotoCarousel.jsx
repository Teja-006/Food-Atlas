import { useCallback, useEffect, useRef, useState } from "react";

const SWIPE_PX = 40; // how far a finger must travel sideways to count as a swipe

// Signed distance of image `i` from the front image, wrapping round the loop
// (0 = front, 1 = next, -1 = previous, ...).
export function offsetOf(i, active, n) {
  let d = (i - active + n) % n;
  if (d > n / 2) d -= n;
  return d;
}

/**
 * Looping photo carousel.
 *  - Laptop / mouse: click the front photo for the next one, click a side photo to bring it
 *    forward, or use the arrows, dots, or the keyboard arrow keys.
 *  - Phone / touch: swipe left for the next photo, swipe right for the previous one.
 * Vertical swipes still scroll the page normally.
 */
export default function PhotoCarousel({ images }) {
  const list = images || [];
  const n = list.length;
  const [active, setActive] = useState(0);
  const touch = useRef(null);
  const swiped = useRef(false);
  const prevOffsets = useRef([]);

  useEffect(() => {
    setActive(0);
  }, [n]);

  const go = useCallback((step) => setActive((a) => (a + step + n) % n), [n]);

  const offsets = list.map((_, i) => offsetOf(i, active, n));
  // A photo that wraps from one end of the loop to the other must jump instantly,
  // otherwise it would visibly slide across the front photo.
  const jumped = offsets.map(
    (o, i) => prevOffsets.current[i] !== undefined && Math.abs(o - prevOffsets.current[i]) > 1
  );
  useEffect(() => {
    prevOffsets.current = offsets;
  });

  if (n === 0) return null;

  if (n === 1) {
    return (
      <div className="pc-single">
        <img src={list[0]} alt="" loading="lazy" />
      </div>
    );
  }

  function onTouchStart(e) {
    const t = e.touches[0];
    touch.current = { x: t.clientX, y: t.clientY };
  }

  function onTouchEnd(e) {
    const start = touch.current;
    touch.current = null;
    if (!start) return;
    const t = e.changedTouches[0];
    const dx = t.clientX - start.x;
    const dy = t.clientY - start.y;
    if (Math.abs(dx) > SWIPE_PX && Math.abs(dx) > Math.abs(dy)) {
      go(dx < 0 ? 1 : -1); // finger moves left -> next photo
      swiped.current = true;
      setTimeout(() => {
        swiped.current = false;
      }, 350);
    }
  }

  function onItemClick(i, offset) {
    if (swiped.current) return;
    if (offset === 0) go(1);
    else setActive(i);
  }

  function onKeyDown(e) {
    if (e.key === "ArrowRight") go(1);
    if (e.key === "ArrowLeft") go(-1);
  }

  return (
    <div className="pc" onKeyDown={onKeyDown}>
      <div className="pc-stage" onTouchStart={onTouchStart} onTouchEnd={onTouchEnd}>
        {list.map((src, i) => {
          const o = offsets[i];
          const abs = Math.abs(o);
          const visible = abs <= 1;
          const oc = Math.max(-2, Math.min(2, o));
          return (
            <button
              type="button"
              key={src + i}
              className={"pc-item" + (jumped[i] ? " jump" : "")}
              style={{
                transform: `translate(-50%,-50%) translateX(${oc * 60}%) translateZ(${-Math.abs(oc) * 90}px) rotateY(${-oc * 24}deg) scale(${1 - Math.abs(oc) * 0.12})`,
                opacity: visible ? 1 - abs * 0.5 : 0,
                zIndex: 10 - abs,
                pointerEvents: visible ? "auto" : "none",
              }}
              onClick={() => onItemClick(i, o)}
              tabIndex={o === 0 ? 0 : -1}
              aria-label={`Photo ${i + 1} of ${n}`}
              aria-current={o === 0}
            >
              <img src={src} alt="" loading="lazy" draggable="false" />
            </button>
          );
        })}
        <button type="button" className="pc-arrow pc-prev" onClick={() => go(-1)} aria-label="Previous photo">
          ‹
        </button>
        <button type="button" className="pc-arrow pc-next" onClick={() => go(1)} aria-label="Next photo">
          ›
        </button>
      </div>

      <div className="pc-foot">
        <span className="pc-hint">
          <span className="pc-hint-mouse">Click the photo for the next one</span>
          <span className="pc-hint-touch">Swipe for more photos</span>
        </span>
        <div className="pc-dots">
          {list.map((_, i) => (
            <button
              type="button"
              key={i}
              className={"pc-dot" + (i === active ? " on" : "")}
              onClick={() => setActive(i)}
              aria-label={`Show photo ${i + 1}`}
            />
          ))}
        </div>
      </div>
    </div>
  );
}