"""Builds docs/french-rule-map.html from the group's map (french-rule-map-embed/french-rule-map.html):
adds the sample toggle, the 'reforms in force' view with year slider and Play, a phone layout for the
hover card, and updated notes. Run: python3 patch_map.py <source map> <output map>"""
import sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src, encoding='utf-8').read()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, (old[:60], n)
    s = s.replace(old, new)

# 1. Extra CSS
css = r"""
.mctl{display:flex;flex-wrap:wrap;gap:8px 14px;align-items:center;margin:0 0 10px}
.seg{display:inline-flex;border:1px solid var(--line);border-radius:6px;overflow:hidden}
.seg button{border:0;border-radius:0;min-height:40px;padding:0 12px;font-size:13px;background:var(--bg);color:var(--ink)}
.seg button+button{border-left:1px solid var(--line)}
.seg button[aria-pressed=true]{background:var(--blue);color:#fff}
.mplay{display:flex;align-items:center;gap:12px;margin:0 0 10px}
.mplay button{min-height:40px;min-width:92px;font-size:13px}
.mplay input[type=range]{flex:1;accent-color:var(--blue);min-width:120px}
.mplay output{font:700 20px/1 Spectral,Georgia,serif;min-width:2.6em;text-align:right;font-variant-numeric:tabular-nums}
.mybig{position:absolute;right:14px;top:6px;font:700 clamp(30px,5vw,56px)/1 Spectral,Georgia,serif;color:light-dark(#14286b,#b8c8f5);opacity:.9;pointer-events:none}
.mkey[hidden],.mplay[hidden],.mybig[hidden],.seg button[hidden]{display:none!important}
.mapfig .mref{stroke-width:3px;vector-effect:non-scaling-stroke}
.mapfig .moff{fill:light-dark(#eef0f5,#1c2550)!important;stroke:light-dark(#eef0f5,#1c2550)!important;cursor:default}
html.s-west .plain li.east{display:none}
.mkey-ref i{border-radius:2px!important;box-shadow:inset 0 0 0 1px rgba(20,40,107,.25)}
.rf{list-style:none;padding:0;margin:10px 0 0}
.rf li{display:grid;gap:1px;border-top:1px solid var(--line);padding:5px 0;color:var(--mut)}
.rf li.on{color:var(--ink)}
.rf li.on span:first-child{font-weight:600}
.rf li span:last-child{font-variant-numeric:tabular-nums;font-size:12px}
@media(max-width:600px){.mapw>div:first-child{display:flex;flex-direction:column}.mctl{order:1}.mplay{order:2}.mapfig{order:3}.mkey{order:4}.mtip{order:5;position:static!important;width:100%!important;margin-top:6px;opacity:1;transform:none}.mtip::after{display:none}.seg button{padding:0 9px;font-size:12px}}
"""
rep('.mtip{width:min(320px,calc(100vw - 8px));max-width:none!important;min-width:0!important;box-sizing:border-box}',
    '.mtip{width:min(320px,calc(100vw - 8px));max-width:none!important;min-width:0!important;box-sizing:border-box}' + css)

# 2. Controls, year label, legends
rep('<div class="mtip" id="mtip" hidden></div>',
    '<div class="mctl"><div class="seg" role="group" aria-label="What the map shows">'
    '<button type="button" data-view="fr" aria-pressed="true">Years of French rule</button>'
    '<button type="button" data-view="ref" aria-pressed="false">Reforms in force, 1780&#8211;1900</button></div>'
    '<div class="seg" role="group" aria-label="Which polities">'
    '<button type="button" data-s="all" aria-pressed="true">All 19</button>'
    '<button type="button" data-s="west" aria-pressed="false">West of the Elbe (13)</button></div></div>'
    '<div class="mplay" hidden><button type="button" id="mplay" aria-label="Play">&#9654; Play</button>'
    '<input type="range" id="myear" min="1780" max="1900" step="1" value="1780" aria-label="Year">'
    '<output id="myl" for="myear">1780</output></div>'
    '<div class="mtip" id="mtip" hidden></div>')
rep('</svg></div>\n<div class="mkey">',
    '</svg><div class="mybig" id="mybig" hidden>1780</div></div>\n<div class="mkey" id="mkey-fr">')
legend = ('<div class="mkey mkey-ref" id="mkey-ref" hidden><span>Reforms in force:</span>'
          + ''.join(f'<span><i style="background:{c}"></i>{k}</span>' for k, c in enumerate(
              ['light-dark(#eceef3,#242c52)', 'light-dark(#c9d5f3,#2b3d7a)', 'light-dark(#8ea7e4,#4061b8)',
               'light-dark(#4b6cc8,#6f8fe6)', 'light-dark(#14286b,#b8c8f5)']))
          + '<span><i style="background:light-dark(#ddcfb3,#5a4c33)"></i>France</span></div>')
i = s.find('<div class="mkey" id="mkey-fr">')
j = s.find('</div></div>', i) + len('</div></div>')
s = s[:j] + '\n' + legend + s[j:]

# 3. Texts
rep('The study compares 19 German polities. Eight were occupied by France for between 3 and 19 years; eleven were never occupied. The 13 polities west of the Elbe form the main sample; the six east of it enter only the whole-sample columns.', 'The study compares 19 German territories. Eight were occupied by France for between 3 and 19 years; eleven were never occupied. The paper\u2019s main results use the 13 territories west of the river Elbe; the six east of it are added as a check.')
rep('The estimated effect in the hover cards is the reduced form of Table 1, column (1): about 0.64 percentage points of urban share per year of French presence (0.339 \u00d7 1.9), an average effect that is only causal under the IV assumptions. Occupation periods in the hover cards are approximate, derived from the years of French presence in the replication data. Borders are approximate: each polity is reconstructed from the modern districts that lay within it in the 19th century, following the historic state and Prussian provincial boundaries (Polish voivodeships and the Kaliningrad region for the eastern provinces). Small enclaves and minor border changes are not shown. France is shown in sand for orientation; river courses are approximate.',
    '<b>The numbers in the cards.</b> The effect shown for each territory is our estimate from the paper\u2019s main analysis (Table 6, column 1): about 0.64 percentage points more of the population living in cities by 1900 for each year of French rule. It is an average, and it measures the effect of the reforms only if French rule changed city growth through the reforms alone and was not itself tied to other causes of growth (the instrumental-variable assumptions). <b>The four reforms.</b> A written civil code, the end of serfdom, the right to buy out feudal dues and the end of guild privileges. Dates, including reforms withdrawn after 1815 and restored later, follow the authors\u2019 coding; as in the paper, the Prussian code of 1794 is not counted, and 1900 marks the German Civil Code, which applied everywhere. The paper\u2019s reform index adds up how long each reform had been in force, so reforms that came early and lasted count most. <b>The map itself.</b> Borders and rivers are approximate: each territory is rebuilt from the modern districts that lay within it in the 19th century, and small enclaves are not shown. Years of French rule in the cards are approximate, derived from the authors\u2019 data. France is shown in sand for orientation.')

# 4. Script: data loader before the main script
k = s.find('<script>', s.find('</section>'))
s = s[:k] + '<script src="site-data.js"></script>\n' + s[k:]

# 5. JS changes
rep('const info=Object.fromEntries(D.pol.map(p=>[p.name,p]));',
    'const info=Object.fromEntries(D.pol.map(p=>[p.name,p]));'
    "const RF=Object.fromEntries(((window.SITE_DATA||{}).reforms||[]).map(r=>[r.name,r]));"
    "const RK=[['code','Civil code'],['serf','Serfdom abolished'],['dues','Feudal dues redeemable'],['guilds','Guilds abolished']];"
    "const inF=(t,a)=>!!a&&((a[0]>0&&t>=a[0]&&(a[1]===0||t<a[1]))||(a[2]>0&&t>=a[2]));"
    "const nRef=(n,t)=>RF[n]?RK.reduce((s,[k])=>s+(inF(t,RF[n][k])?1:0),0):0;"
    "const RCOL=['light-dark(#eceef3,#242c52)','light-dark(#c9d5f3,#2b3d7a)','light-dark(#8ea7e4,#4061b8)','light-dark(#4b6cc8,#6f8fe6)','light-dark(#14286b,#b8c8f5)'];"
    "let view='fr',samp='all',yr=1780,timer=null;"
    "const dts=a=>{if(!(a[0]>0))return '';let t=a[0]===1900?'1900 (German Civil Code)':'from '+a[0];if(a[1]>0)t+=', suspended '+a[1]+(a[2]>0?', back '+a[2]:'');return t};"
    "const refCard=n=>{const p=info[n],r=RF[n]||{},c=nRef(n,yr);"
    "return `<div class=\"mt-h\"><i style=\"background:${RCOL[c]}\"></i><b>${esc(SH[n])}</b></div>"
    "<div class=\"mt-s\"><strong>${c} of 4</strong> reforms in force in ${yr}</div>"
    "<ul class=\"rf\">${RK.map(([k,l])=>{const a=r[k]||[0,0,0],on=inF(yr,a);return `<li class=\"${on?'on':''}\"><span>${on?'\\u2713 ':''}${l}</span><span>${dts(a)}</span></li>`}).join('')}</ul>"
    "<div class=\"mt-s\" style=\"margin-top:8px\">${p.fp>0?`French rule: ${p.fp} years`:'Never under French rule'} \\u00b7 ${p.west?'west':'east'} of the Elbe</div>`};")
rep('<li data-n="${esc(p.name)}"><span>${esc(SH[p.name]||p.name)}</span><span class="tag">',
    '<li data-n="${esc(p.name)}"${p.west?\'\':\' class="east"\'}><span>${esc(SH[p.name]||p.name)}</span><span class="tag">')
old_path = ("g+=`<path d=\"${v.d}\" data-n=\"${esc(n)}\" class=\"reg ${tr?'mtr':(p.west?'mco':'mce')}${act===n?' act':''}\" "
            "style=\"${tr?`--m:color-mix(in srgb,var(--red) ${Math.round(40+60*p.fp/19)}%,var(--bg));fill:var(--m);stroke:var(--m)`:''}\"></path>`}")
new_path = ("const off=samp==='west'&&!p.west;"
            "if(view==='ref'){const c=nRef(n,yr);g+=`<path d=\"${v.d}\" data-n=\"${esc(n)}\" class=\"reg mref${off?' moff':''}${act===n?' act':''}\" style=\"fill:${RCOL[c]};stroke:${RCOL[c]}\"></path>`}else "
            "g+=`<path d=\"${v.d}\" data-n=\"${esc(n)}\" class=\"reg ${tr?'mtr':(p.west?'mco':'mce')}${off?' moff':''}${act===n?' act':''}\" "
            "style=\"${tr&&!off?`--m:color-mix(in srgb,var(--red) ${Math.round(40+60*p.fp/19)}%,var(--bg));fill:var(--m);stroke:var(--m)`:''}\"></path>`}")
rep(old_path, new_path)
rep('tip.hidden=false;const tw=tip.offsetWidth', "if(view==='ref')tip.innerHTML=refCard(act);tip.hidden=false;const tw=tip.offsetWidth")
rep("const r=e.target.closest('.reg');", "const r=e.target.closest('.reg:not(.moff)');")
rep('const mro=new ResizeObserver(mdraw)',
    "const root=document.documentElement,pb=document.getElementById('mplay'),yin=document.getElementById('myear'),yl=document.getElementById('myl'),yb=document.getElementById('mybig'),pw=document.querySelector('.mplay');"
    "if(!window.SITE_DATA)document.querySelector('[data-view=\"ref\"]').hidden=true;"
    "const setYear=t=>{yr=t;yin.value=t;yl.textContent=t;yb.textContent=t;mdraw()};"
    "const stop=()=>{clearInterval(timer);timer=null;pb.innerHTML='&#9654; Play';pb.setAttribute('aria-label','Play')};"
    "pb.addEventListener('click',()=>{if(timer){stop();return}if(yr>=1900)setYear(1780);pb.innerHTML='&#10074;&#10074; Pause';pb.setAttribute('aria-label','Pause');timer=setInterval(()=>{if(yr>=1900){stop();return}setYear(yr+1)},120)});"
    "yin.addEventListener('input',()=>{stop();setYear(+yin.value)});"
    "document.querySelectorAll('[data-view]').forEach(b=>b.addEventListener('click',()=>{view=b.dataset.view;document.querySelectorAll('[data-view]').forEach(x=>x.setAttribute('aria-pressed',String(x===b)));const ref=view==='ref';pw.hidden=!ref;yb.hidden=!ref;document.getElementById('mkey-fr').hidden=ref;document.getElementById('mkey-ref').hidden=!ref;if(!ref)stop();mdraw()}));"
    "document.querySelectorAll('[data-s]').forEach(b=>b.addEventListener('click',()=>{samp=b.dataset.s;document.querySelectorAll('[data-s]').forEach(x=>x.setAttribute('aria-pressed',String(x===b)));root.classList.toggle('s-west',samp==='west');if(act&&samp==='west'&&!info[act].west)act=null;mdraw()}));"
    "const mro=new ResizeObserver(mdraw)")
rep('<title>Where France ruled: German polities, 1792–1815</title>', '<title>Where France ruled: German polities, 1792–1815</title>', 1) if '<title>Where France ruled: German polities, 1792–1815</title>' in s else None

# 6. Two-way link with the host page (lists of territories live in docs/index.html)
rep('const mdraw=()=>{',
    "const mdraw=()=>{if(window.parent!==window)window.parent.postMessage({type:'french-rule-map:state',view:view,year:yr,sample:samp,act:act},'*');")
rep('const mro=new ResizeObserver(mdraw)',
    "window.addEventListener('message',e=>{const d=e.data;if(!d||d.type!=='french-rule-map:hover')return;const n=d.name||null;if(n&&(!info[n]||(samp==='west'&&!info[n].west)))return;setAct(n)});"
    "const mro=new ResizeObserver(mdraw)")

# 7. Clearer wording in the hover card; the page can set the view and the year
rep('<span>of reform by 1900</span>', '<span>each reform in force by 1900, on average</span>')
rep("window.addEventListener('message',e=>{const d=e.data;if(!d||d.type!=='french-rule-map:hover')return;",
    "window.addEventListener('message',e=>{const d=e.data;if(d&&d.type==='french-rule-map:set'){if(d.view&&d.view!==view){const b=document.querySelector('[data-view=\"'+d.view+'\"]');if(b)b.click()}if(d.year){stop();setYear(+d.year)}return}if(!d||d.type!=='french-rule-map:hover')return;")
open(dst, 'w', encoding='utf-8').write(s)
print('written', dst, len(s))
