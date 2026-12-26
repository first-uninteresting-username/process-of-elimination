// for i from n − 1 down to 1 do
//     j ← random integer such that 0 ≤ j ≤ i
//     exchange a[j] and a[i]
// Explanation from https://en.wikipedia.org/wiki/Fisher%E2%80%93Yates_shuffle

export function shuffleArray<T>(list: T[]): T[] {
  let l = [...list];
  for (let i = l.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [l[i], l[j]] = [l[j]!, l[i]!];
  }
  return l;
}
