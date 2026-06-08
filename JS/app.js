const teams = [
  { name: "Argentina", code: "ar", confederation: "CONMEBOL", highlight: true },
  { name: "Brazil", code: "br", confederation: "CONMEBOL", highlight: true },
  { name: "Uruguay", code: "uy", confederation: "CONMEBOL", highlight: true },
  { name: "Colombia", code: "co", confederation: "CONMEBOL", highlight: true },
  { name: "Ecuador", code: "ec", confederation: "CONMEBOL", highlight: true },
  { name: "Paraguay", code: "py", confederation: "CONMEBOL", highlight: true },
  { name: "United States", code: "us", confederation: "CONCACAF", highlight: false },
  { name: "Canada", code: "ca", confederation: "CONCACAF", highlight: false },
  { name: "Mexico", code: "mx", confederation: "CONCACAF", highlight: false },
  { name: "Panama", code: "pa", confederation: "CONCACAF", highlight: false },
  { name: "Curacao", code: "cw", confederation: "CONCACAF", highlight: false },
  { name: "Haiti", code: "ht", confederation: "CONCACAF", highlight: false },
  { name: "Japan", code: "jp", confederation: "AFC", highlight: false },
  { name: "South Korea", code: "kr", confederation: "AFC", highlight: false },
  { name: "Iran", code: "ir", confederation: "AFC", highlight: false },
  { name: "Uzbekistan", code: "uz", confederation: "AFC", highlight: false },
  { name: "Jordan", code: "jo", confederation: "AFC", highlight: false },
  { name: "Australia", code: "au", confederation: "AFC", highlight: false },
  { name: "Qatar", code: "qa", confederation: "AFC", highlight: false },
  { name: "Saudi Arabia", code: "sa", confederation: "AFC", highlight: false },
  { name: "Iraq", code: "iq", confederation: "AFC", highlight: false },
  { name: "Morocco", code: "ma", confederation: "CAF", highlight: false },
  { name: "Tunisia", code: "tn", confederation: "CAF", highlight: false },
  { name: "Egypt", code: "eg", confederation: "CAF", highlight: false },
  { name: "Algeria", code: "dz", confederation: "CAF", highlight: false },
  { name: "Ghana", code: "gh", confederation: "CAF", highlight: false },
  { name: "Cape Verde", code: "cv", confederation: "CAF", highlight: false },
  { name: "Senegal", code: "sn", confederation: "CAF", highlight: false },
  { name: "South Africa", code: "za", confederation: "CAF", highlight: false },
  { name: "Ivory Coast", code: "ci", confederation: "CAF", highlight: false },
  { name: "DR Congo", code: "cd", confederation: "CAF", highlight: false },
  { name: "Germany", code: "de", confederation: "UEFA", highlight: false },
  { name: "Switzerland", code: "ch", confederation: "UEFA", highlight: false },
  { name: "France", code: "fr", confederation: "UEFA", highlight: false },
  { name: "Spain", code: "es", confederation: "UEFA", highlight: false },
  { name: "Portugal", code: "pt", confederation: "UEFA", highlight: false },
  { name: "Netherlands", code: "nl", confederation: "UEFA", highlight: false },
  { name: "Croatia", code: "hr", confederation: "UEFA", highlight: false },
  { name: "Austria", code: "at", confederation: "UEFA", highlight: false },
  { name: "Belgium", code: "be", confederation: "UEFA", highlight: false },
  { name: "England", code: "gb", confederation: "UEFA", highlight: false },
  { name: "Norway", code: "no", confederation: "UEFA", highlight: false },
  { name: "Scotland", code: "gb", confederation: "UEFA", highlight: false },
  { name: "Bosnia and Herzegovina", code: "ba", confederation: "UEFA", highlight: false },
  { name: "Sweden", code: "se", confederation: "UEFA", highlight: false },
  { name: "Turkey", code: "tr", confederation: "UEFA", highlight: false },
  { name: "Czech Republic", code: "cz", confederation: "UEFA", highlight: false },
  { name: "New Zealand", code: "nz", confederation: "OFC", highlight: false }
];

const confederationOrder = ["CONMEBOL", "CONCACAF", "AFC", "CAF", "UEFA", "OFC"];
const confederationLabels = {
  CONMEBOL: "CONMEBOL · Sudamérica",
  CONCACAF: "CONCACAF · Norte, Centroamérica y Caribe",
  AFC: "AFC · Asia",
  CAF: "CAF · África",
  UEFA: "UEFA · Europa",
  OFC: "OFC · Oceanía"
};

const apiBase = "https://restcountries.com/v3.1/alpha?fields=name,flags,capital,population,region,cca2,cca3,subregion";
const cargarBoton = document.querySelector("#cargar");
const buscarInput = document.querySelector("#buscar");
const contador = document.querySelector("#contador");
const galeria = document.querySelector("#galeria");

let allCountries = [];
let loaded = false;

function normalizeText(text) {
  return String(text ?? "")
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "");
}

function formatPopulation(value) {
  return new Intl.NumberFormat("es-ES").format(Number(value ?? 0));
}

function getCapital(country) {
  if (!country.capital || !country.capital.length) {
    return "Sin dato";
  }

  return country.capital.join(", ");
}

function getFlag(country) {
  return country.flags?.png || country.flags?.svg || "https://placehold.co/600x400/0f172a/e5eefb?text=Sin+bandera";
}

function buildCard(country) {
  return `
    <article class="card ${country.highlight ? "card--highlight" : ""}">
      <div class="card__flag-wrap">
        <img class="card__flag" src="${getFlag(country)}" alt="Bandera de ${country.displayName}" loading="lazy">
      </div>
      <div class="card__body">
        <div class="card__meta-row">
          <span class="badge">${country.confederation}</span>
          ${country.highlight ? '<span class="badge badge--gold">Sudamérica</span>' : ""}
        </div>
        <h2>${country.displayName}</h2>
        <p><strong>Capital:</strong> ${getCapital(country)}</p>
        <p><strong>Población:</strong> ${formatPopulation(country.population)}</p>
        <p><strong>Región:</strong> ${country.region}${country.subregion ? ` · ${country.subregion}` : ""}</p>
      </div>
    </article>
  `;
}

function groupByConfederation(countries) {
  const grouped = new Map();

  for (const confederation of confederationOrder) {
    grouped.set(confederation, []);
  }

  for (const country of countries) {
    if (!grouped.has(country.confederation)) {
      grouped.set(country.confederation, []);
    }
    grouped.get(country.confederation).push(country);
  }

  return confederationOrder
    .filter((confederation) => grouped.has(confederation) && grouped.get(confederation).length > 0)
    .map((confederation) => ({
      confederation,
      label: confederationLabels[confederation] || confederation,
      countries: grouped.get(confederation)
    }));
}

function renderCountries(countries) {
  const visibleCount = countries.length;
  contador.textContent = `${visibleCount} selecciones visibles`;

  if (!visibleCount) {
    galeria.innerHTML = `
      <p class="empty-state">No se encontraron selecciones con ese filtro.</p>
    `;
    return;
  }

  const sections = groupByConfederation(countries)
    .map(({ label, countries: groupCountries }) => `
      <section class="group">
        <header class="group__header">
          <h2>${label}</h2>
          <span>${groupCountries.length} selecciones</span>
        </header>
        <div class="grid">
          ${groupCountries.map(buildCard).join("")}
        </div>
      </section>
    `)
    .join("");

  galeria.innerHTML = sections;
}

function filterCountries() {
  const query = normalizeText(buscarInput.value.trim());

  if (!loaded) {
    contador.textContent = "Todavia no se cargaron datos";
    return;
  }

  if (!query) {
    renderCountries(allCountries);
    return;
  }

  const filtered = allCountries.filter((country) => {
    const haystack = normalizeText([
      country.displayName,
      country.confederation,
      country.region,
      country.subregion,
      getCapital(country)
    ].join(" "));

    return haystack.includes(query);
  });

  renderCountries(filtered);
}

async function loadCountries() {
  const codes = teams.map((team) => team.code).join(",");
  galeria.innerHTML = `<p class="empty-state">Cargando datos...</p>`;
  contador.textContent = "Cargando datos...";
  cargarBoton.disabled = true;

  try {
    const response = await fetch(`${apiBase}&codes=${codes}`);
    if (!response.ok) {
      throw new Error(`Error ${response.status}`);
    }

    const data = await response.json();
    const byCode = new Map(data.map((country) => [country.cca2?.toLowerCase() || country.cca3?.toLowerCase(), country]));

    allCountries = teams
      .map((team) => {
        const country =
          byCode.get(team.code.toLowerCase()) ||
          data.find((item) => normalizeText(item.name?.common) === normalizeText(team.name));

        if (!country) {
          return null;
        }

        return {
          ...country,
          displayName: team.name,
          confederation: team.confederation,
          highlight: team.highlight
        };
      })
      .filter(Boolean)
      .sort((a, b) => {
        const orderA = confederationOrder.indexOf(a.confederation);
        const orderB = confederationOrder.indexOf(b.confederation);

        if (orderA !== orderB) {
          return orderA - orderB;
        }

        if (a.highlight !== b.highlight) {
          return a.highlight ? -1 : 1;
        }

        return a.displayName.localeCompare(b.displayName, "es");
      });

    loaded = true;
    renderCountries(allCountries);
  } catch (error) {
    console.error(error);
    loaded = false;
    contador.textContent = "No se pudieron cargar los datos";
    galeria.innerHTML = `
      <p class="empty-state">No se pudieron cargar los datos desde la API.</p>
    `;
  } finally {
    cargarBoton.disabled = false;
  }
}

cargarBoton.addEventListener("click", loadCountries);
buscarInput.addEventListener("input", filterCountries);

contador.textContent = "Pulsa 'Cargar datos' para comenzar";
galeria.innerHTML = `
  <p class="empty-state">La galería cargará selecciones clasificadas al Mundial 2026.</p>
`;
