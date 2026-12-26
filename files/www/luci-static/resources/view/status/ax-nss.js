'use strict';
'require view';
'require fs';
'require poll';

return view.extend({
 handleSave: null,
 handleSaveApply: null,
 handleReset: null,
 render: function() {
  const box = E('div'), stamp = E('small'), history = new Map();
  const refresh = async () => {
   try {
    const data = await fs.exec('/usr/libexec/ax-nss', []);
    if (data.code || !data.stdout) throw new Error('Нет ответа от ax-nss');
    const parts = data.stdout.trim().split(/^@@/m).filter(Boolean);
    const blocks = parts.map((part, i) => {
     const [label, ...lines] = part.trim().split('\n');
     const missing = !lines.length;
     const item = E('details', {class:'cbi-section'}, [
      E('summary',{style:'cursor:pointer;font-weight:600;padding:8px'},document.createTextNode(label)),
      E('pre',{style:'overflow:auto;max-height:28em;white-space:pre;font-size:13px'},document.createTextNode(missing ? 'Нет данных от драйвера или датчика' : lines.join('\n')))
     ]);
     item.open = history.has(label) ? history.get(label) : i < 3;
     item.ontoggle = () => history.set(label,item.open);
     const pre = item.querySelector('pre');
     if (box.children[i]) {
      const old = box.children[i].querySelector('pre');
      requestAnimationFrame(() => { pre.scrollTop=old.scrollTop; pre.scrollLeft=old.scrollLeft; });
     }
     return item;
    });
    box.replaceChildren(...blocks);
    stamp.textContent = 'Обновлено в ' + new Date().toLocaleTimeString();
   } catch(e) { stamp.textContent = 'Не удалось обновить данные. ' + e.message; }
  };
  poll.add(refresh, 10);
  return E('div', {}, [
   E('h2',{},'Qualcomm NSS'),
   E('p',{},[E('button',{class:'btn',click:refresh},'Обновить'), '  ',stamp]),box
  ]);
 }
});
