var fs = require('fs');
var base = 'E:/PoetryCloud/entry/src/main/ets';

// 1. Fix Camera3D.ets - add explicit types
var cam = fs.readFileSync(base + '/components/cosmic/Camera3D.ets', 'utf8');
cam = cam.replace(
  'const forward = Vec3.sub(this.target, this.position).normalize()',
  'const forward: Vec3 = Vec3.sub(this.target, this.position)\n    forward.normalize()'
);
cam = cam.replace(
  'right.crossVectors(forward, this.up).normalize()',
  'right.crossVectors(forward, this.up)\n    right.normalize()'
);
cam = cam.replace(
  'camUp.crossVectors(right, forward).normalize()',
  'camUp.crossVectors(right, forward)\n    camUp.normalize()'
);
cam = cam.replace(
  'const fwd = Vec3.sub(this.target, this.position)',
  'const fwd: Vec3 = Vec3.sub(this.target, this.position)'
);
fs.writeFileSync(base + '/components/cosmic/Camera3D.ets', cam);
console.log('Camera3D fixed');

// 2. Fix DataImporter.ets
var imp = fs.readFileSync(base + '/common/database/DataImporter.ets', 'utf8');
imp = imp.replace('} catch (e) {', '} catch (_e) {');
imp = imp.replace(
  'import { CosmicLayoutEngine, poetPosition } from',
  'import { CosmicLayoutEngine, poetPosition, Position3D } from'
);
imp = imp.replace(
  'const planetPos = this.layoutEngine.getPlanetAroundStarPosition',
  'const planetPos: Position3D = this.layoutEngine.getPlanetAroundStarPosition'
);
fs.writeFileSync(base + '/common/database/DataImporter.ets', imp);
console.log('DataImporter fixed');

// 3. Fix CosmosMainPage.ets - poet variable not defined in builder
var main = fs.readFileSync(base + '/pages/CosmosMainPage.ets', 'utf8');
// Find the builder block that references 'poet' and fix it
// The issue is in buildInfoPanel where 'const poet = ...' was used in @Builder which doesn't support that
main = main.replace(
  "if (this.viewModel.getSelectedPoet() !== null) {\n        Text(this.viewModel.getSelectedPoet()!.name)\n          .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#E8E8F0')\n\n        Text(this.viewModel.getSelectedPoet()!.poemCount + '首诗')\n          .fontSize(14).fontColor('#AAAACC')",
  "if (this.viewModel.getSelectedPoet() !== null) {\n        Text(this.viewModel.getSelectedPoet()!.name)\n          .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#E8E8F0')\n\n        Text(this.viewModel.getSelectedPoet()!.poemCount + '首诗')\n          .fontSize(14).fontColor('#AAAACC')"
);
// Replace the "查看诗集" button to use getter instead of 'poet'
var oldBtn = "Button('查看诗集').fontSize(15).fontColor('#FFFFFF')\n          .backgroundColor('rgba(68, 102, 204, 0.45)')\n          .border({ width: 1, color: 'rgba(136, 170, 255, 0.5)', style: BorderStyle.Solid })\n          .borderRadius(18).padding({ left: 24, right: 24, top: 8, bottom: 8 })\n          .onClick(() => {\n            router.pushUrl({\n              url: 'pages/StarDetailPage',\n              params: { starId: poet.id, galaxyId: poet.dynastyId }\n            })\n          })";
var newBtn = "Button('查看诗集').fontSize(15).fontColor('#FFFFFF')\n          .backgroundColor('rgba(68, 102, 204, 0.45)')\n          .border({ width: 1, color: 'rgba(136, 170, 255, 0.5)', style: BorderStyle.Solid })\n          .borderRadius(18).padding({ left: 24, right: 24, top: 8, bottom: 8 })\n          .onClick(() => {\n            const poet = this.viewModel.getSelectedPoet();\n            if (poet) {\n              router.pushUrl({\n                url: 'pages/StarDetailPage',\n                params: { starId: poet.id, galaxyId: poet.dynastyId }\n              });\n            }\n          })";
main = main.replace(oldBtn, newBtn);
fs.writeFileSync(base + '/pages/CosmosMainPage.ets', main);
console.log('CosmosMainPage fixed');

// 4. Fix CosmosViewModel.ets - relationalStore import
var vm = fs.readFileSync(base + '/viewmodel/CosmosViewModel.ets', 'utf8');
vm = vm.replace(
  "import { relationalStore } from '@ohos.data.relationalStore'",
  "import relationalStore from '@ohos.data.relationalStore'"
);
vm = vm.replace(
  'const store: relationalStore.RdbStore | null',
  'const store: relationalStore.RdbStore | null'
);
fs.writeFileSync(base + '/viewmodel/CosmosViewModel.ets', vm);
console.log('CosmosViewModel fixed');

console.log('All fixes applied');
