import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api";
import { useAuth } from "../auth.jsx";
import { catOf, grad } from "../data/mock";
import { useRestaurant } from "../data/restaurants";
import PhotoCarousel from "../components/PhotoCarousel.jsx";
import "../restaurant.css";

export default function Restaurant() {
  const { id } = useParams();
  const { r, error } = useRestaurant(id);
  const { user } = useAuth();
  const navigate = useNavigate();
  const [saved, setSaved] = useState(false);
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState("");
  const [heroOk, setHeroOk] = useState(true);

  useEffect(() => {
    if (!user) { setSaved(false); return undefined; }
    let live = true;
    api.savedPlaces()
      .then((d) => live && setSaved((d.items || []).some((p) => String(p.id) === String(id))))
      .catch(() => {});
    return () => { live = false; };
  }, [user, id]);

  const toggleSave = async () => {
    if (!user) return navigate("/login", { state: { from: `/restaurant/${id}` } });
    setBusy(true); setMsg("");
    try {
      if (saved) await api.unsavePlace(id); else await api.savePlace(id);
      setSaved(!saved);
    } catch (e) { setMsg(e.message); } finally { setBusy(false); }
  };

  if (error) return <div className="rv-page"><p className="meta">{error}</p><Link to="/explore">Back to Explore</Link></div>;
  if (!r) return <div className="rv-page meta">Loading…</div>;

  const c = catOf(r.cat);
  const dest = Number.isFinite(r.lat) && Number.isFinite(r.lng)
    ? `${r.lat},${r.lng}`
    : encodeURIComponent(`${r.name} ${r.address}`);
  const morePhotos = (r.images || []).slice(1); // everything after the main image

  return (
    <div className="rv-page">
      <div className="rv-grid">
        {/* ---------- left column: main image, name, about, menu ---------- */}
        <div className="rv-main">
          <div className="rv-hero" style={{ background: grad(c) }}>
            {r.image && heroOk ? (
              <img src={r.image} alt="" onError={() => setHeroOk(false)} />
            ) : (
              <span className="rv-hero-empty">No photo yet</span>
            )}
            <button
              type="button"
              className={"rv-heart" + (saved ? " on" : "")}
              onClick={toggleSave}
              disabled={busy}
              aria-label={saved ? "Remove from favourites" : "Save as favourite"}
              title={saved ? "Remove from favourites" : "Save as favourite"}
            >
              {saved ? "♥" : "♡"}
            </button>
          </div>

          <div className="rv-head">
            <h1>{r.name}</h1>
            <p className="meta">★ {r.rating.toFixed(1)} · {[r.primary, r.area].filter(Boolean).join(" · ")}</p>
          </div>

          {r.about && (
            <section className="rv-about">
              <h2 className="rv-h2">About</h2>
              <p>{r.about}</p>
            </section>
          )}

          {r.menu_image && (
            <section className="rv-menu">
              <h2 className="rv-h2">Menu</h2>
              <a
                className="rv-menu-frame"
                href={r.menu_image}
                target="_blank"
                rel="noopener noreferrer"
                title="Open the full menu"
              >
                <img src={r.menu_image} alt="Menu" loading="lazy" />
              </a>
              <p className="meta rv-note">Tap the menu to open it full size.</p>
            </section>
          )}
        </div>

        {/* ---------- right column: details, then more photos ---------- */}
        <div className="rv-side">
          <aside className="box rv-details">
            <h3>Details</h3>
            <dl>
              {r.phone && (<><dt>Phone</dt><dd><a href={`tel:${r.phone}`}>{r.phone}</a></dd></>)}
              {r.business_email && (<><dt>Email</dt><dd><a href={`mailto:${r.business_email}`}>{r.business_email}</a></dd></>)}
              {r.cuisine && (<><dt>Cuisine</dt><dd>{r.cuisine}</dd></>)}
              {r.address && (<><dt>Address</dt><dd>{r.address}</dd></>)}
              {r.hours && (<><dt>Hours</dt><dd>{r.hours}</dd></>)}
            </dl>

            <a
              className="btn rv-btn rv-btn-first"
              href={`https://www.google.com/maps/dir/?api=1&destination=${dest}`}
              target="_blank"
              rel="noopener noreferrer"
            >
              Get directions
            </a>

            {(r.zomato_url || r.swiggy_url) && (
              <div className="rv-delivery">
                {r.zomato_url && (
                  <a className="btn ghost rv-btn" href={r.zomato_url} target="_blank" rel="noopener noreferrer">
                    Zomato
                  </a>
                )}
                {r.swiggy_url && (
                  <a className="btn ghost rv-btn" href={r.swiggy_url} target="_blank" rel="noopener noreferrer">
                    Swiggy
                  </a>
                )}
              </div>
            )}

            <button type="button" className="btn ghost rv-btn rv-save" onClick={toggleSave} disabled={busy}>
              {saved ? "Saved · Remove" : "Save this place"}
            </button>
            {msg && <p className="meta rv-note">{msg}</p>}
          </aside>

          {morePhotos.length > 0 && (
            <section className="box rv-photos">
              <h2 className="rv-h2">More photos</h2>
              <PhotoCarousel images={morePhotos} />
            </section>
          )}
        </div>
      </div>

      <section className="rv-reviews">
        <h2 className="rv-h2">Reviews</h2>
        <p className="meta">Reviews are coming soon.</p>
      </section>
    </div>
  );
}