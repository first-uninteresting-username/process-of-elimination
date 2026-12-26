import { parseArgs } from "util";
import { shuffleArray } from "./rand";

const { values } = parseArgs({
  args: Bun.argv.slice(2),
  options: {
    data: { type: "string", short: "d" },
    file: { type: "string", short: "f" },
  },
  allowPositionals: false,
});

let data: string;

if (values.data !== undefined) {
  data = values.data;
} else if (values.file !== undefined) {
  const file = Bun.file(values.file);
  if ((await file.exists()) === false) {
    console.error(`file ${values.file} does not exist`);
    process.exit(1);
  }
  data = await file.text();
} else {
  console.error("no data to work with");
  process.exit(1);
}

let items: string[] = [];
for (const line of data.split("\n")) {
  for (const item of line.split(",")) {
    if (item !== "") {
      items.push(item);
    }
  }
}

if (items.length === 0) {
  console.error("no data to work with");
  process.exit(1);
}
while (items.length > 1) {
  const rand = shuffleArray(items);
  for (const item of rand) {
    if (items.length === 1) {
      break;
    }
    if (confirm(`Delete ${item}?`)) {
      items.splice(items.indexOf(item), 1);
    }
  }
}

console.log(`You chose ${items[0]}`);
process.exit(0);
