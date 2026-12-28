import { parseArgs } from "util";
import { shuffleArray } from "./rand";
import { version } from "../package.json";

const usage = `Usage: poe (-d <data> | -f <file>)

Flags:
  -d, --data      Comma separated list of items
  -f, --file      CSV file containing items
  -h, --help      Print help
  -v, --version   Print version

If both -f and -d are passed, -d takes priority.`;

const help = `Interactively choose one item from CSV list.

${usage}`;

function parseFlags() {
  try {
    return parseArgs({
      args: Bun.argv.slice(2),
      options: {
        data: { type: "string", short: "d" },
        file: { type: "string", short: "f" },
        help: { type: "boolean", short: "h" },
        version: { type: "boolean", short: "v" },
      },
      allowPositionals: false,
      strict: true,
    }).values;
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    console.error(`\n${help}`);
    process.exit(1);
  }
}

const values = parseFlags();

if (values.help) {
  console.log(help);
  process.exit(0);
}

if (values.version) {
  console.log(`${version} (process-of-elimination)`);
  process.exit(0);
}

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
  console.error(usage);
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
