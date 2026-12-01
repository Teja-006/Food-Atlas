import { useCallback, useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { GoogleMap, InfoWindow, useJsApiLoader } from "@react-google-maps/api";
import { MarkerClusterer } from "@googlemaps/markerclusterer";
import { api } from "../api";
import { DEFAULT_CENTER, ratingLabel } from "../lib/mapkit";
import { pinIcon } from "../lib/markerIcons";

const MAX_MARKERS = 200;
const containerStyle = { width: "100%", height: "100%" };
const LOADER_ID = "food-atlas-google-maps";
const MAP_OPTIONS = { streetViewControl: false, mapTypeControl: false, fullscreenControl: false };

export default function MapPage() {
  const { isLoaded, loadError } = useJsApiLoader({
    id: LOADER_ID,
    googleMapsApiKey: import.meta.env.VITE_GOOGLE_MAPS_API_KEY,
  });

  const mapRef = useRef(null);
  const clusterRef = useRef(null);
  const [category, setCategory] = useState("All");
  const [cats, setCats] = useState([]);
  const [items, setItems] = useState([]);
  const [total, setTotal] = useState(0);
  const [bbox, setBbox] = useState(null);
  const [focus, setFocus] = useState(null);
  const [active, setActive] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    api.categories().then(setCats).catch(() => {});
  }, []);

  const reportBounds = useCallback(() => {
    const b = mapRef.current?.getBounds();
    if (!b) return;
    const sw = b.getSouthWest();
    const ne = b.getNorthEast();
    setBbox(`${sw.lng()},${sw.lat()},${ne.lng()},${ne.lat()}`);
  }, []);

  const onLoad = useCallback((map) => {
    mapRef.current = map;
    reportBounds();
  }, [reportBounds]);

  useEffect(() => {
    if (!bbox) return undefined;
    let live = true;
    api
      .listRestaurants({
        category: category === "All" ? "" : category,
        bbox,
        sort: "rating",
        limit: MAX_MARKERS,
      })
      .then((d) => {
        if (!live) return;
        setItems(d.items || []);
        setTotal(d.total || 0);
        setError("");
      })
      .catch((e) => live && setError(e.message));
    return () => {
      live = false;
    };
  }, [bbox, category]);

  // Build the clustered markers whenever the list changes.
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !window.google) return;
    const g = window.google.maps;

    if (!clusterRef.current) {
      clusterRef.current = new MarkerClusterer({
        map,
        markers: [],
        renderer: {
          render: ({ count, position }) =>
            new g.Marker({
              position,
              label: { text: String(count), color: "#ffffff", fontWeight: "700", fontSize: "13px" },
              icon: {
                path: g.SymbolPath.CIRCLE,
                scale: 18,
                fillColor: "#a8814a",
                fillOpacity: 1,
                strokeColor: "#ffffff",
                strokeWeight: 2,
              },
              zIndex: Number(g.Marker.MAX_ZINDEX) + count,
            }),
        },
      });
    }

    const cluster = clusterRef.current;
    cluster.clearMarkers();

    const markers = items.map((r) => {
      const label = ratingLabel(r.rating);
      const m = new g.Marker({
        position: { lat: r.lat, lng: r.lng },
        title: r.name,
        icon: pinIcon(label, false),
      });
      m.addListener("click", () => {
        setFocus([r.lat, r.lng]);
        setActive(r);
      });
      m.addListener("mouseover", () => m.setIcon(pinIcon(label, true)));
      m.addListener("mouseout", () => m.setIcon(pinIcon(label, false)));
      return m;
    });

    cluster.addMarkers(markers);
  }, [items]);

  useEffect(() => {
    return () => clusterRef.current?.clearMarkers();
  }, []);

  useEffect(() => {
    if (focus && mapRef.current) {
      mapRef.current.panTo({ lat: focus[0], lng: focus[1] });
      mapRef.current.setZoom(16);
    }
  }, [focus]);

  const locate = () =>
    navigator.geolocation.getCurrentPosition(
      (p) => setFocus([p.coords.latitude, p.coords.longitude]),
      () => setError("Location permission was denied.")
    );

  const choose = (r) => {
    setFocus([r.lat, r.lng]);
    setActive(r);
  };

  return (
    <main className="mapview">
      <aside className="map-side">
        <div className="map-tools">
          <label className="inline">
            Category
            <select value={category} onChange={(e) => setCategory(e.target.value)}>
              <option>All</option>
              {cats.map((c) => <option key={c.name}>{c.name}</option>)}
            </select>
          </label>
          <button className="btn btn-ghost" onClick={locate}>Near me</button>
        </div>

        {loadError && <p className="error" role="alert">Could not load the map. Check the API key.</p>}
        {error && <p className="error" role="alert">{error}</p>}

        <p className="muted small">
          Showing {items.length} of {total} in this area
          {total > MAX_MARKERS && ". Zoom in to see more."}
        </p>

        <ul className="map-list">
          {items.map((r) => (
            <li key={r.id}>
              <button onClick={() => choose(r)}>
                <span className="stamp pin">{ratingLabel(r.rating)}</span>
                <span>
                  <strong>{r.name}</strong>
                  <br />
                  <span className="muted small">{r.cuisine}</span>
                </span>
              </button>
            </li>
          ))}
        </ul>
      </aside>

      <div className="map-canvas">
        {isLoaded ? (
          <GoogleMap
            mapContainerStyle={containerStyle}
            center={DEFAULT_CENTER}
            zoom={12}
            onLoad={onLoad}
            onIdle={reportBounds}
            onClick={() => setActive(null)}
            options={MAP_OPTIONS}
          >
            {active && (
              <InfoWindow
                position={{ lat: active.lat, lng: active.lng }}
                onCloseClick={() => setActive(null)}
              >
                <div className="map-popup">
                  <strong>{active.name}</strong>
                  <div>{active.cuisine}</div>
                  {active.address && <div className="map-popup-addr">{active.address}</div>}
                  <Link to={`/restaurant/${active.id}`}>View details →</Link>
                </div>
              </InfoWindow>
            )}
          </GoogleMap>
        ) : (
          <p className="muted small" style={{ padding: 20 }}>Loading map…</p>
        )}
      </div>
    </main>
  );
}