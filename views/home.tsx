export function Home() {
  return (
    <>
      <section className="hero">
        <h1>Vos résultats d'analyses, en ligne et en toute sécurité</h1>
        <p>
          Le laboratoire du Centre Médical El-Chaï publie vos bulletins dès leur
          validation. Munissez-vous de votre reçu d'examen pour y accéder.
        </p>
        <a className="btn btn-primary" href="/resultats">
          Consulter mes résultats
        </a>
      </section>

      {/* <section className="services">
        <article className="card">
          <h2>Hématologie</h2>
          <p>Numération formule sanguine, hémoglobine, plaquettes…</p>
        </article>
        <article className="card">
          <h2>Biochimie</h2>
          <p>Glycémie, bilan lipidique, fonction rénale et hépatique…</p>
        </article>
        <article className="card">
          <h2>Hormonologie</h2>
          <p>Prolactine, bilan thyroïdien et autres dosages hormonaux…</p>
        </article>
      </section> */}
    </>
  );
}
