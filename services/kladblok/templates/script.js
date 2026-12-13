const blad = document.getElementById("blad");
let wachttijd;

// Bij het openen: haal de bewaarde tekst op en zet ze in het tekstvak.
async function laadTekst() {
    const antwoord = await fetch("/api/tekst");
    const gegevens = await antwoord.json();
    blad.value = gegevens.tekst;
}

// Stuur de hele tekst naar Python.
async function bewaarTekst() {
    await fetch("/api/tekst", {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ tekst: blad.value }),
    });
}

// Bij elke toets: wacht tot je even stopt met typen, en bewaar dan.
blad.addEventListener("input", () => {
    clearTimeout(wachttijd);
    wachttijd = setTimeout(bewaarTekst, 500);
});

laadTekst();