import { useEffect, useState } from "react";
import { Link, NavLink, useNavigate } from "react-router-dom";
import { catOf, grad } from "../data/mock";
import { api, savedPlacesOnce, clearSavedCache } from "../api";
import { useAuth } from "../auth.jsx";
import Logo from "./Logo.jsx";

export function Navbar() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const [open, setOpen] = useState(false);
  const cls = ({ isActive }) => (isActive ? "on" : "");
  const initial = (user?.name || user?.email || "?")[0].toUpperCase();

  async function handleLogout() {
    setOpen(false);
    await logout();
    navigate("/");
  }

  return (
    <nav className={open ? "nav-open" : ""}>
      <div className="wrap nav-row">
        <Link className="nav-logo" to="/" onClick={() => setOpen(false)} aria-label="Food Atlas home">
  <Logo size={59}/>
</Link>

        <div className="links">
          <NavLink to="/explore" className={cls} onClick={() => setOpen(false)}>Explore</NavLink>
          <NavLink to="/map" className={cls} onClick={() => setOpen(false)}>Map</NavLink>
          <NavLink to="/add" className={cls} onClick={() => setOpen(false)}>Add a place</NavLink>
        </div>

        <div className="nav-right">
          {user ? (
            <>
              <Link className="btn acct avatar-link" to="/profile" onClick={() => setOpen(false)}>
                {user.photo_url ? (
                  <img className="avatar-thumb" src={user.photo_url} alt="" />
                ) : (
                  <span className="avatar-thumb avatar-fallback">{initial}</span>
                )}
              </Link>
              <button type="button" className="logout-icon-btn" onClick={handleLogout} title="Log out" aria-label="Log out">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                  <polyline points="16 17 21 12 16 7" />
                  <line x1="21" y1="12" x2="9" y2="12" />
                </svg>
              </button>
            </>
          ) : (
            <Link className="btn acct" to="/login" onClick={() => setOpen(false)}>Log in</Link>
          )}
          <button
            type="button"
            className="nav-toggle"
            onClick={() => setOpen((o) => !o)}
            aria-expanded={open}
            aria-label={open ? "Close menu" : "Open menu"}
          >
            <span /><span /><span />
          </button>
        </div>
      </div>
    </nav>
  );
}

export function Footer() {
  return (
    <footer>
      <div className="wrap">
        <div>
          <h3>Food Atlas</h3>
          <p>Find places worth eating at, from famous kitchens to street stalls only locals know.</p>
          <h3>Our mission</h3>
          <p>Make it easy to find places worth eating at, whether it’s a famous kitchen or a street stall only locals know.</p>
        </div>
        <div>
          <h3>Discover</h3>
          <Link to="/explore">Explore</Link>
          <Link to="/map">Map</Link>
          <Link to="/add">Add a place</Link>
        </div>
        <div>
          <h3>Legal</h3>
          <Link to="/terms">Terms and Conditions</Link>
          <Link to="/privacy">Privacy Policy</Link>
        </div>
      </div>
      <div className="footer-bottom">
  <span>© 2026 Food Atlas</span>
  <span>Made for food lovers in Hyderabad.</span>
</div>
    </footer>
  );
}

export function Visual({ r, children }) {
  const [bad, setBad] = useState(false);
  return (
    <div className="ph" style={{ background: grad(catOf(r.cat)) }}>
      {r.image && !bad ? <img src={r.image} alt="" loading="lazy" onError={() => setBad(true)} /> : <span>{r.name[0]}</span>}
      {children}
    </div>
  );
}

export function RestaurantCard({ r, big }) {
  const { user } = useAuth();
  const [saved, setSaved] = useState(false);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");

  useEffect(() => {
    let active = true;
    if (!user) {
      setSaved(false);
      return () => { active = false; };
    }
    // Shared request: all cards on the page wait for the same single call.
    savedPlacesOnce()
      .then((data) => {
        if (active) setSaved((data.items || []).some((item) => String(item.id) === String(r.id)));
      })
      .catch(() => {});
    return () => { active = false; };
  }, [user, r.id]);

  async function toggleSaved() {
    if (!user) {
      setMessage("Log in to save places.");
      return;
    }
    setBusy(true);
    setMessage("");
    try {
      if (saved) {
        await api.unsavePlace(r.id);
        setSaved(false);
      } else {
        await api.savePlace(r.id);
        setSaved(true);
      }
      // The cached list is now out of date, so the next read must fetch fresh data.
      clearSavedCache();
    } catch (error) {
      setMessage(error.message || "Could not update saved place.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <article className={"card" + (big ? " big" : "")}>
      <Link className="restaurant-card-link" to={`/restaurant/${r.id}`}>
        <Visual r={r}><div className="rate">{r.rating.toFixed(1)}</div></Visual>
        <div className="info">
          <h3>{r.name}</h3>
          <div className="meta">{[r.primary, r.area].filter(Boolean).join(" · ")}</div>
        </div>
      </Link>
      <div className="save-row">
        <button className="save-place-btn" type="button" onClick={toggleSaved} disabled={busy}>
          {busy ? "Saving…" : saved ? "♥ Saved" : "♡ Save place"}
        </button>
        {message && <span className="save-place-message">{message}</span>}
      </div>
    </article>
  );
}

export function Grid({ list, min, dense }) {
  if (dense) return <div className="grid dense">{list.map((r) => <RestaurantCard key={r.id} r={r} />)}</div>;
  const style = min ? { gridTemplateColumns: `repeat(auto-fill,minmax(${min}px,1fr))` } : undefined;
  return (
    <div className="grid" style={style}>
      {list.map((r) => <RestaurantCard key={r.id} r={r} big={!!min} />)}
    </div>
  );
}

export function Status({ loading, error, children }) {
  if (loading) return <p className="meta">Loading restaurants…</p>;
  if (error) return <p className="meta">Couldn’t load restaurants: {error}</p>;
  return children;
}

export function CategoryTile({ c }) {
  return (
    <Link className="cat" to={`/explore?category=${encodeURIComponent(c.name)}`} style={{ background: grad(c) }}>
      <b>{c.name}</b>
    </Link>
  );
}