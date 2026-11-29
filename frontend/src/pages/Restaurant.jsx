import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api";
import { useAuth } from "../auth.jsx";
import { catOf, grad } from "../data/mock";
import { useRestaurant } from "../data/restaurants";
import ImageCarousel3D from "../components/ImageCarousel3D.jsx";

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

  if (error) return <div className="wrap pad"><p className="meta">{error}</p><Link to="/explore">Back to Explore</Link></div>;
  if (!r) return <div className="wrap pad meta">Loading…</div>;

  const c = catOf(r.cat);
  const dest = Number.isFinite(r.lat) && Number.isFinite(r.lng) ? `${r.lat},${r.lng}` : encodeURIComponent(`${r.name} ${r.address}`);
  const galleryImages = (r.images || []).slice(1); // the rest, after the hero shot

  return (
    <div className="wrap rst-page">
      <div className="rst-hero" style={{ background: grad(c) }}>
        {r.image && heroOk ? (
          <img src={r.image} alt="" onError={() => setHeroOk(false)} />
        ) : (
          <span className="rst-hero-fallback">No photo yet</span>
        )}
        <button
          type="button"
          className={"heart-btn" + (saved ? " on" : "")}
          onClick={toggleSave}
          disabled={busy}
          aria-label={saved ? "Remove from favourites" : "Save as favourite"}
          title={saved ? "Remove from favourites" : "Save as favourite"}
        >
          {saved ? "♥" : "♡"}
        </button>
      </div>

      <h1 className="rst-title">{r.name}</h1>
      <p className="meta">★ {r.rating.toFixed(1)} · {[r.primary, r.area].filter(Boolean).join(" · ")}</p>

      {r.menu_image && (
        <div className="rst-menu">
          <h2 className="rst-h2">Menu</h2>
          <img src={r.menu_image} alt="Menu" loading="lazy" />
        </div>
      )}

      <div className="two">
        <div>
          {r.about && (
            <>
              <h2 className="rst-h2">About</h2>
              <p style={{ color: "var(--mute)" }}>{r.about}</p>
            </>
          )}

          {galleryImages.length > 0 && (
            <>
              <h2 className="rst-h2">Photos</h2>
              <ImageCarousel3D images={galleryImages} />
            </>
          )}

          <h2 className="rst-h2">Reviews</h2>
          <p className="meta">Reviews are coming soon.</p>
        </div>

        <aside className="box" style={{ alignSelf: "start" }}>
          <h3 style={{ fontSize: 22 }}>Details</h3>
          <dl>
            {r.phone && (<><dt>Phone</dt><dd><a href={`tel:${r.phone}`}>{r.phone}</a></dd></>)}
            {r.business_email && (<><dt>Email</dt><dd><a href={`mailto:${r.business_email}`}>{r.business_email}</a></dd></>)}
            {r.cuisine && (<><dt>Cuisine</dt><dd>{r.cuisine}</dd></>)}
            {r.address && (<><dt>Address</dt><dd>{r.address}</dd></>)}
            {r.hours && (<><dt>Hours</dt><dd>{r.hours}</dd></>)}
          </dl>

          <a
            className="btn"
            style={{ width: "100%", marginTop: 20, textAlign: "center" }}
            href={`https://www.google.com/maps/dir/?api=1&destination=${dest}`}
            target="_blank"
            rel="noopener noreferrer"
          >
            Get directions
          </a>

          {(r.zomato_url || r.swiggy_url) && (
            <div className="delivery-links">
              {r.zomato_url && (
                <a className="btn ghost" style={{ width: "100%" }} href={r.zomato_url} target="_blank" rel="noopener noreferrer">
                  Order on Zomato
                </a>
              )}
              {r.swiggy_url && (
                <a className="btn ghost" style={{ width: "100%" }} href={r.swiggy_url} target="_blank" rel="noopener noreferrer">
                  Order on Swiggy
                </a>
              )}
            </div>
          )}

          <button className="btn ghost" style={{ width: "100%", marginTop: 10 }} onClick={toggleSave} disabled={busy}>
            {saved ? "Saved · Remove" : "Save this place"}
          </button>
          {msg && <p className="meta" style={{ marginTop: 10 }}>{msg}</p>}
        </aside>
      </div>
    </div>
  );
}