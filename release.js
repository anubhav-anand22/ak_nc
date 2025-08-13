import readline from "readline/promises";
import yaml from "yaml";
import fs from "fs";
import { spawn } from "node:child_process";
import dotEnv from "dotenv";
import {Octokit} from '@octokit/rest'

dotEnv.config();

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

const fileContents = fs.readFileSync("pubspec.yaml", "utf8");
const data = yaml.parseDocument(fileContents);

const main = async () => {
  const type = (
    await rl.question("Update type\n1)patch\n2)minor\n3)major\n")
  ).trim();
  const { log } = console;
  const previousVersion = data.get("version");
  log(`Previous version: ${previousVersion}`);
  const previousVersionArr = previousVersion
    .split(/\.|\+/g)
    .map((e) => parseInt(e));
  switch (type) {
    case "1": {
      previousVersionArr[2] = previousVersionArr[2] + 1;
      break;
    }
    case "2": {
      previousVersionArr[1] = previousVersionArr[1] + 1;
      previousVersionArr[2] = 0;
      break;
    }
    case "3": {
      previousVersionArr[0] = previousVersionArr[0] + 1;
      previousVersionArr[1] = 0;
      previousVersionArr[2] = 0;
      break;
    }
    default: {
      main();
      return;
    }
  }

  previousVersionArr[3] = previousVersionArr[3] + 1;
  const newVersion = `${previousVersionArr[0]}.${previousVersionArr[1]}.${previousVersionArr[2]}+${previousVersionArr[3]}`;
  log(`New version ${newVersion}`);

  //TODO:
  //NEW VERSION WRITE
  data.set("version", newVersion);
  const yamlStr = data.toString();
  fs.writeFileSync("pubspec.yaml", yamlStr, "utf8");

  //deleting previous release apk(s)
  const outputFolderPath = "./build/app/outputs/flutter-apk";
  const outputFolderContent = await fs.promises.readdir(outputFolderPath);
  outputFolderContent.forEach((e) => fs.unlinkSync(`${outputFolderPath}/${e}`));

  //building apk
  // execSync("flutter build apk --flavor prod -t lib/main.dart", {})
  await runCommand("flutter", [
    "build",
    "apk",
    "--flavor",
    "prod",
    "-t",
    "lib/main.dart",
  ]);

  const outputFolderContent2 = await fs.promises.readdir(outputFolderPath);
  if (!outputFolderContent2.includes("app-prod-release.apk"))
    throw new Error("app-prod-release.apk not found");

  const newApkName = `ak_nk-[${newVersion}].apk`;

  const newPath = `${outputFolderPath}/${newApkName}`;

  fs.renameSync(`${outputFolderPath}/app-prod-release.apk`, newPath);

  log(newPath);

  githubRelease(newVersion, newPath, newApkName);
};

const runCommand = (command, args) => {
  return new Promise((resolve) => {
    const child = spawn(command, args, { stdio: "inherit" });

    child.on("error", (code) => {
      resolve(code);
    });
    child.on("exit", (code) => {
      resolve(code);
    });
    child.on("close", (code) => {
      resolve(code);
    });
  });
};

main().then(() => {
  rl.close();
});

const githubRelease = async (newVersion, newApkPath, apkName) => {
  const GITHUB_TOKEN = process.env.GITHUB_TOKEN;

  const octokit = new Octokit({ auth: GITHUB_TOKEN });

  const obj = {
    name: data.name,
    description: data.description,
    disclaimer:
      "This project is intended solely for educational purposes. Its creator does not endorse or encourage theft, piracy, or any illegal activities.",
    developer: "Anubhav Anand",
    appVersion: newVersion,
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

  const release = await octokit.repos.createRelease({
    owner: "anubhav-anand22",
    repo: "ak_nc_release",
    tag_name: newVersion,
    name: newVersion,
    body: base64,
    draft: false,
    prerelease: false,
  });

  console.log(`✅ Release created: ${release.data.html_url}`);

  const apkData = fs.readFileSync(newApkPath);

  const upload = await octokit.repos.uploadReleaseAsset({
    owner: "anubhav-anand22",
    repo: "ak_nc_release",
    release_id: release.data.id,
    name: apkName,
    data: apkData,
    headers: {
      "content-type": "application/vnd.android.package-archive",
      "content-length": apkData.length,
    },
  });

  console.log(`📦 APK uploaded: ${upload.data.browser_download_url}`);
};
//----------------------------------------------------------------------------------------------------------------------------------------------------

// import yaml from "js-yaml"
// import fs from "fs"
// import clipboardy from "clipboardy"

// const fileContents = fs.readFileSync("pubspec.yaml", "utf8");
// const data = yaml.load(fileContents);

// const obj = {
//   name: data.name,
//   description: data.description,
//   disclaimer:
//     "This project is intended solely for educational purposes. Its creator does not endorse or encourage theft, piracy, or any illegal activities.",
//   developer: "Anubhav Anand",
//   appVersion: data.version,
//   notice: {
//     version: 0,
//     expire: new Date().getTime(),
//     title: "",
//     description: "",
//     links: [],
//   },
// };

// const objStr = JSON.stringify(obj);
// const base64 = Buffer.from(objStr).toString("base64");

// clipboardy.writeSync(base64);
// console.log(base64);
// console.log(obj);
