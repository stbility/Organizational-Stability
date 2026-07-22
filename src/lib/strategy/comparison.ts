export interface StrategyPoint { intensity:number; stability:number; }
export function strategyCurves(){ const intensity=[0,20,40,60,80,100]; return { traditional:intensity.map((x)=>({intensity:x,stability:Math.max(0,100-x*.82)})), dualRhythm:intensity.map((x)=>({intensity:x,stability:Math.min(100,70+x*.22)})) }; }
