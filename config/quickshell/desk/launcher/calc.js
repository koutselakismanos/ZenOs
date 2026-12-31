.pragma library

// A small recursive parser for + - * / ^ %, brackets and decimals.
// Returns the answer as text, or "" when the input is not a sum.
function solve(input) {
    const src = input.replace(/\s+/g, "").replace(/×/g, "*").replace(/÷/g, "/").replace(/=$/, "");
    if (!/^[0-9.+\-*\/^%()]+$/.test(src) || !/[0-9)%][+\-*\/^%]/.test(src)) return "";
    let pos = 0;
    const eat = c => src[pos] === c && ++pos > 0;

    function sum() {
        let v = product();
        for (;;) {
            if (eat("+")) v += product();
            else if (eat("-")) v -= product();
            else return v;
        }
    }
    function product() {
        let v = signed();
        for (;;) {
            if (eat("*")) v *= signed();
            else if (eat("/")) v /= signed();
            else return v;
        }
    }
    function signed() {
        if (eat("-")) return -signed();
        if (eat("+")) return signed();
        const v = atom();
        return eat("^") ? Math.pow(v, signed()) : v;
    }
    function atom() {
        let v;
        if (eat("(")) {
            v = sum();
            if (!eat(")")) return NaN;
        } else {
            const m = /^(\d+\.?\d*|\.\d+)/.exec(src.slice(pos));
            if (!m) return NaN;
            pos += m[0].length;
            v = Number(m[0]);
        }
        while (eat("%")) v /= 100;
        return v;
    }

    const v = sum();
    return pos === src.length && isFinite(v) ? String(Number(v.toPrecision(12))) : "";
}
