import { parseArgs } from "util";

const { values } = parseArgs({
  args: Bun.argv.slice(),
  options: {
    data: { type: "string", short: "d" },
    data_file: { type: "string", short: "f" },
  },
  allowPositionals: false,
});

let data: string;

if (values.data === undefined && values.data_file === undefined) {
  console.error("no data to work with");
  process.exit(1);
} else if (values.data !== undefined) {
  data = values.data;
} else if (values.data_file !== undefined) {
  const file = Bun.file(values.data_file);
  if ((await file.exists()) === false) {
    console.error(`file ${values.data_file} does not exist`);
    process.exit(1);
  }
  data = await file.text();
}
