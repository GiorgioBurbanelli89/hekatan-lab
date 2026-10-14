import { dotnet } from './_framework/dotnet.js'
const { getAssemblyExports, getConfig, runMain } = await dotnet.create();
const config = getConfig();
const exports = await getAssemblyExports(config.mainAssemblyName);
window.calcpadLabWasm = { ready:true, convert:(c)=>exports.CalcpadLabEngine.ConvertLab(c||''), convertCtl:(c,j)=>exports.CalcpadLabEngine.ConvertLabWithControls(c||'',j||null) };
window.dispatchEvent(new Event('calcpad-lab-wasm-ready'));
runMain();
