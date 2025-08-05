import yaml from "js-yaml"
import fs from "fs"
import clipboardy from "clipboardy"

const fileContents = fs.readFileSync("pubspec.yaml", "utf8");
const data = yaml.load(fileContents);

const obj = {
  name: data.name,
  description: data.description,
  disclaimer:
    "This project is intended solely for educational purposes. Its creator does not endorse or encourage theft, piracy, or any illegal activities.",
  developer: "Anubhav Anand",
  appVersion: data.version,
  notice: {
    version: 0,
    expire: new Date().getTime(),
    title: "",
    description: "",
    links: [],
  },
};

const objStr = JSON.stringify(obj);
const base64 = Buffer.from(objStr).toString("base64");

clipboardy.writeSync(base64);
console.log(base64);
console.log(obj);
