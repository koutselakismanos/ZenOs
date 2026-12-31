.pragma library

// Every typed word has to appear. The start of a word counts for more than its
// middle, and the name counts for more than the rest. 0 means no match.
function score(query, name, more) {
    const words = query.toLowerCase().split(/\s+/).filter(w => w);
    const own = name.toLowerCase(), all = own + " " + more.toLowerCase();
    let total = words.length ? 0 : 1;
    for (const w of words) {
        if (startsWord(own, w)) total += 8;
        else if (startsWord(all, w)) total += 4;
        else if (own.includes(w)) total += 2;
        else if (all.includes(w)) total += 1;
        else return 0;
    }
    return total;
}

function startsWord(text, word) {
    for (let i = text.indexOf(word); i >= 0; i = text.indexOf(word, i + 1))
        if (i === 0 || " -_./,(:".includes(text[i - 1])) return true;
    return false;
}

// The rows that match, best first; ties keep their order.
function filter(query, rows) {
    return rows.map((row, i) => ({ row, i, s: score(query, row.title, row.words ?? row.sub ?? "") }))
        .filter(m => m.s > 0)
        .sort((a, b) => b.s - a.s || a.i - b.i)
        .map(m => m.row);
}
