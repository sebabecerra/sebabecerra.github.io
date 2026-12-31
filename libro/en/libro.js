(function(){
var es=document.documentElement.lang.slice(0,2)==='es';
function guardar(v){try{localStorage.setItem('lenguaje',v)}catch(e){}}
function leer(){try{return localStorage.getItem('lenguaje')||'R'}catch(e){return 'R'}}
function elegir(v){document.querySelectorAll('.tabs').forEach(function(t){
  t.querySelectorAll('.tab').forEach(function(p){p.hidden=p.dataset.lang!==v});
  t.querySelectorAll('.tabbar button').forEach(function(b){b.setAttribute('aria-selected',b.textContent===v)})});
  var e=v==='Python'?'py':'r';document.querySelectorAll('.page-inner img').forEach(function(i){
    var s=i.getAttribute('src')||'',n=s.replace(/-(r|py)\.png$/,'-'+e+'.png');if(n!==s)i.setAttribute('src',n)})}
function pestanas(){document.querySelectorAll('.tabs').forEach(function(t){
  if(t.querySelector('.tabbar'))return;
  var bar=document.createElement('div');bar.className='tabbar';bar.setAttribute('role','tablist');
  t.querySelectorAll('.tab').forEach(function(p){var b=document.createElement('button');b.type='button';b.setAttribute('role','tab');b.textContent=p.dataset.lang;
    b.addEventListener('click',function(){var y=t.getBoundingClientRect().top;elegir(b.textContent);guardar(b.textContent);
      var c=document.querySelector('.body-inner');if(c)c.scrollTop+=t.getBoundingClientRect().top-y;});bar.appendChild(b)});
  t.insertBefore(bar,t.firstChild)});elegir(leer())}
function idioma(){var h=document.querySelector('.book-header');if(!h||h.querySelector('.idioma'))return;
  var a=document.createElement('a');a.className='btn pull-right idioma';a.textContent=es?'English':'Español';
  var f=location.pathname.split('/').pop()||'index.html';if(!/\.html$/.test(f))f='index.html';
  a.href=(es?'../en/':'../es/')+f;h.insertBefore(a,h.firstChild)}
function cdf(x){var t=1/(1+.2316419*Math.abs(x)),d=.3989423*Math.exp(-x*x/2);
  var p=d*t*(.3193815+t*(-.3565638+t*(1.781478+t*(-1.821256+t*1.330274))));return x>0?1-p:p}
function abanico(){document.querySelectorAll('.abanico-vivo').forEach(function(c){
  if(c.children.length)return;
  var obs=[2.9,2.5,2.2,2.4,2.6,3.0,3.5,3.9,4.2,4.2,4.5],cen=[4.5,4.7];
  for(var i=0;i<=11;i++)cen.push(4.7-1.2*i/11);for(i=1;i<=8;i++)cen.push(3.5-.5*i/8);while(cen.length<26)cen.push(3);
  var n=function(v,d){v=v.toFixed(d);return es?v.replace('.',','):v};
  c.innerHTML='<label for="sig">'+(es?'Error típico a doce meses: ':'Typical twelve-month error: ')+'<output></output></label><input id="sig" type="range" min="0.3" max="2.5" step="0.02" value="0.88"><svg viewBox="0 0 700 300" role="img" aria-label="'+(es?'Abanico de inflación':'Inflation fan chart')+'"></svg><p class="res"></p>';
  var inp=c.querySelector('input'),svg=c.querySelector('svg');
  function X(m){return 34+m*(650/35)}function Y(v){return 270-(v+2)*(250/12)}
  function dib(){var s=+inp.value,o='';
    c.querySelector('output').textContent=n(s,2)+(es?' puntos':' points');
    [-2,0,2,4,6,8,10].forEach(function(v){o+='<line x1="34" x2="690" y1="'+Y(v)+'" y2="'+Y(v)+'" stroke="#e6e6e6"/><text x="26" y="'+(Y(v)+4)+'" text-anchor="end" font-size="12" fill="#666">'+v+'</text>'});
    [[1.645,'#d3e5fa'],[.954,'#a8cbf4'],[.426,'#7bb0ed']].forEach(function(b){var up=[],dn=[];
      cen.forEach(function(v,h){var d=b[0]*s*Math.min(1,Math.sqrt(h/12));up.push(X(10+h)+','+Y(v+d));dn.unshift(X(10+h)+','+Y(v-d))});
      o+='<polygon points="'+up.concat(dn).join(' ')+'" fill="'+b[1]+'"/>'});
    o+='<line x1="34" x2="690" y1="'+Y(3)+'" y2="'+Y(3)+'" stroke="#666" stroke-dasharray="5 4"/><text x="38" y="'+(Y(3)+38)+'" font-size="12" fill="#666">'+(es?'Meta: 3%':'Target: 3%')+'</text>';
    o+='<polyline fill="none" stroke="#191919" stroke-width="2.5" points="'+obs.map(function(v,m){return X(m)+','+Y(v)}).join(' ')+'"/>';
    o+='<polyline fill="none" stroke="#12519b" stroke-width="2.5" points="'+cen.map(function(v,h){return X(10+h)+','+Y(v)}).join(' ')+'"/>';
    [[0,'2026'],[12,'2027'],[24,'2028']].forEach(function(a){o+='<text x="'+X(a[0])+'" y="292" font-size="12" fill="#666">'+a[1]+'</text>'});
    svg.innerHTML=o;var p=100*(1-cdf((4-3.5)/s));
    c.querySelector('.res').textContent=es?'Probabilidad de inflación sobre 4% en diciembre de 2027: '+n(p,0)+'%. Intervalo de 90%: '+n(3.5-1.645*s,1)+' a '+n(3.5+1.645*s,1)+'%. Datos simulados.':'Probability of inflation above 4% in December 2027: '+n(p,0)+'%. 90% interval: '+n(3.5-1.645*s,1)+' to '+n(3.5+1.645*s,1)+'%. Simulated data.'}
  inp.addEventListener('input',dib);dib()})}
function argumento(){document.querySelectorAll('.argumento-vivo').forEach(function(c){
  if(c.children.length)return;
  var T=[['Colo Colo',65],['Universidad de Chile',57],['Universidad Católica',55],['Everton',44],['Coquimbo Unido',44],['Deportes Limache',43],['Deportes La Serena',42],['Ñublense',42],['Deportes Concepción',39],['Palestino',38],['Huachipato',38],["O'Higgins",35],['Audax Italiano',34],['Cobresal',33],['Unión La Calera',33],['Universidad de Concepción',26]];
  var Q=es?[['¿Quién ganó?','Colo Colo fue campeón con 8 puntos de ventaja',[0]],['¿Fue parejo?','Doce equipos terminaron separados por solo 11 puntos',[3,4,5,6,7,8,9,10,11,12,13,14]],['¿Quién descendió?','Unión La Calera descendió con los mismos puntos que Cobresal',[13,14]],['Sin pregunta','Puntos por equipo, Liga de Primera 2026',[]]]
  :[['Who won?','Colo Colo took the title by 8 points',[0]],['Was it close?','Twelve teams finished within just 11 points of each other',[3,4,5,6,7,8,9,10,11,12,13,14]],['Who went down?','Unión La Calera went down on the same points as Cobresal',[13,14]],['No question','Points by team, Liga de Primera 2026',[]]];
  c.innerHTML='<div class="preguntas"></div><p class="titular" aria-live="polite"></p><div class="filas"></div>';
  var P=c.querySelector('.preguntas'),F=c.querySelector('.filas');
  T.forEach(function(t){var d=document.createElement('div');d.className='fila';d.innerHTML='<span></span><i><b></b></i><em></em>';d.children[0].textContent=t[0];d.querySelector('b').style.width=t[1]/65*100+'%';d.children[2].textContent=t[1];F.appendChild(d)});
  function ver(k){c.querySelector('.titular').textContent=Q[k][1];
    [].forEach.call(P.children,function(b,j){b.setAttribute('aria-pressed',j===k)});
    [].forEach.call(F.children,function(d,j){d.classList.toggle('on',Q[k][2].indexOf(j)>=0)})}
  Q.forEach(function(q,k){var b=document.createElement('button');b.type='button';b.textContent=q[0];b.addEventListener('click',function(){ver(k)});P.appendChild(b)});ver(3)})}
function ojo(){document.querySelectorAll('.ojo-vivo').forEach(function(c){
  if(c.children.length)return;
  var N=es?{barra:'Barras',circulo:'Círculos',angulo:'Ángulos'}:{barra:'Bars',circulo:'Circles',angulo:'Angles'};
  var S,k,err;
  c.innerHTML='<p class="paso" aria-live="polite"></p><svg viewBox="0 0 400 200" role="img" aria-label="'+(es?'Dos formas para comparar':'Two shapes to compare')+'"></svg><div class="resp"><label for="est"></label><input id="est" type="range" min="5" max="100" step="1" value="50"><button type="button"></button></div><div class="fin"></div>';
  var q=function(s){return c.querySelector(s)},inp=q('input');
  function mezclar(a){for(var i=a.length-1;i>0;i--){var j=Math.floor(Math.random()*(i+1)),t=a[i];a[i]=a[j];a[j]=t}return a}
  function empezar(){S=mezclar(['barra','barra','barra','circulo','circulo','circulo','angulo','angulo','angulo']).map(function(t){return{t:t,p:20+Math.floor(Math.random()*66),izq:Math.random()<.5,g:Math.random()*360,h:Math.random()*360}});
    k=0;err={barra:[],circulo:[],angulo:[]};q('.fin').textContent='';q('svg').style.display=q('.resp').style.display='';ver()}
  function forma(t,v,x,giro){
    if(t==='barra')return '<rect x="'+(x-28)+'" y="'+(185-170*v)+'" width="56" height="'+170*v+'" fill="#257de0"/>';
    if(t==='circulo')return '<circle cx="'+x+'" cy="100" r="'+80*Math.sqrt(v)+'" fill="#257de0"/>';
    var a=giro*Math.PI/180,b=a+v*2.4,r=85,f=function(z){return (x+r*Math.cos(z)).toFixed(1)+' '+(100+r*Math.sin(z)).toFixed(1)};
    return '<path d="M'+x+' 100L'+f(a)+'A'+r+' '+r+' 0 0 1 '+f(b)+'Z" fill="#257de0"/>'}
  function rot(){q('label').textContent=(es?'La chica es ':'The small one is ')+inp.value+(es?'% de la grande':'% of the large one')}
  function ver(){var s=S[k];q('.paso').textContent=(k+1)+(es?' de 9. ¿Qué porcentaje de la grande es la chica?':' of 9. What percentage of the large one is the small one?');
    q('svg').innerHTML=forma(s.t,s.izq?1:s.p/100,105,s.g)+forma(s.t,s.izq?s.p/100:1,295,s.h);inp.value=50;rot();q('button').textContent=es?'Responder':'Answer'}
  function fin(){q('svg').style.display=q('.resp').style.display='none';q('.paso').textContent=es?'Tu error promedio, en puntos':'Your average error, in points';
    var F=q('.fin'),m=Object.keys(N).map(function(t){return[t,err[t].reduce(function(a,b){return a+b},0)/3]}),mx=Math.max(1,m[0][1],m[1][1],m[2][1]);
    m.forEach(function(x){var d=document.createElement('div');d.className='fila on';d.innerHTML='<span></span><i><b></b></i><em></em>';d.children[0].textContent=N[x[0]];d.querySelector('b').style.width=100*x[1]/mx+'%';var v=x[1].toFixed(1);d.children[2].textContent=es?v.replace('.',','):v;F.appendChild(d)});
    var p=document.createElement('p');p.textContent=es?'Son solo tres intentos por tipo, así que el azar pesa. Tus respuestas no salen de esta página.':'That is only three tries per type, so luck matters. Your answers never leave this page.';F.appendChild(p);
    var b=document.createElement('button');b.type='button';b.textContent=es?'Otra vez':'Try again';b.addEventListener('click',empezar);F.appendChild(b)}
  inp.addEventListener('input',rot);
  q('.resp button').addEventListener('click',function(){err[S[k].t].push(Math.abs(+inp.value-S[k].p));k++;if(k<9)ver();else fin()});
  empezar()})}
function forma(){document.querySelectorAll('.forma-vivo').forEach(function(c){
  if(c.children.length)return;
  var b='img/'+(es?'cap03-':'ch03-');
  var Q=es?[['¿Cuánto es?','','Un número','Una sola cifra no necesita gráfico. Escríbela grande y di qué mide: las mujeres ocupadas ganaron en promedio 21,7% menos que los hombres en 2025.'],['¿Cómo cambió?','serie','Línea','El tiempo va de izquierda a derecha y la línea une valores que se siguen.'],['¿Dónde es mayor?','orden','Puntos o barras, en orden','Ordena por el dato que responde la pregunta, no por el alfabeto.'],['¿Cómo se reparte?','distribucion','Histograma','Muestra a todos, también a quienes están lejos del promedio.'],['¿De qué se compone?','partes','Barra apilada al 100%','Pocas partes, en el mismo orden, con la importante pegada al borde.']]
  :[['How much is it?','','A number','A single figure needs no chart. Write it large and say what it measures: employed women earned 21.7% less than men on average in 2025.'],['How did it change?','serie','Line','Time runs from left to right and the line joins values that follow one another.'],['Where is it largest?','orden','Dots or bars, in order','Sort by the figure that answers the question, not by the alphabet.'],['How is it spread?','distribucion','Histogram','It shows everyone, including those far from the average.'],['What is it made of?','partes','100% stacked bar','Few parts, in the same order, with the important one against the edge.']];
  c.innerHTML='<div class="preguntas"></div><p class="titular" aria-live="polite"></p><p class="por"></p><div class="cifra">'+(es?'-21,7%':'-21.7%')+'</div><img alt="">';
  var P=c.querySelector('.preguntas'),I=c.querySelector('img');
  function ver(k){[].forEach.call(P.children,function(x,j){x.setAttribute('aria-pressed',j===k)});
    c.querySelector('.titular').textContent=Q[k][2];c.querySelector('.por').textContent=Q[k][3];
    c.querySelector('.cifra').hidden=!!Q[k][1];I.hidden=!Q[k][1];if(Q[k][1]){I.src=b+Q[k][1]+'-r.png';I.alt=Q[k][2]}}
  Q.forEach(function(q,k){var x=document.createElement('button');x.type='button';x.textContent=q[0];x.addEventListener('click',function(){ver(k)});P.appendChild(x)});ver(0)})}
function cargar(u,s){return new Promise(function(si,no){var e=document.createElement('script');e.src=u;e.onload=si;e.onerror=no;document.head.appendChild(e)})}
function interactivas(){var L=[].slice.call(document.querySelectorAll('.interactiva:not(.lista)'));if(!L.length)return;
  L.forEach(function(d){d.classList.add('lista')});
  var p=window.Plotly?Promise.resolve():cargar('../libs/plotly-geo.min.js').then(function(){return cargar('../libs/mundo.js')});
  p.then(function(){return Promise.all(L.map(function(d){var n=d.getAttribute('data-fig');
    return cargar('img/'+n+'.js').then(function(){var g=window.FIGURAS[n],x=document.createElement('div');x.className='lienzo';
      d.insertBefore(x,d.firstChild);d.classList.add('viva');
      return Plotly.newPlot(x,g.data,Object.assign({autosize:true,font:{family:getComputedStyle(d).fontFamily,color:'#191919',size:12}},g.layout),{responsive:true,displayModeBar:false,scrollZoom:false})})}))})
  .catch(function(e){L.forEach(function(d){d.classList.remove('viva')})})}
function embudo(){document.querySelectorAll('.embudo-vivo').forEach(function(c){
  if(c.children.length)return;
  var D=[["Ormuz","Hormuz",[["Arabia Saudita","Saudi Arabia",5.55],["Irak","Iraq",3.28],["Emiratos Árabes","UAE",2.05],["Irán","Iran",1.59],["Kuwait","Kuwait",1.49],["Catar","Qatar",0.66],["Otros","Other",0.11]],[["China","China",5.4],["Resto de Asia y Oceanía","Rest of Asia and Oceania",2.26],["India","India",2.05],["Corea del Sur","South Korea",1.75],["Japón","Japan",1.7],["Europa","Europe",0.59],["Estados Unidos","United States",0.43],["Otros","Other",0.58]]],["Malaca","Malacca",[["Arabia Saudita","Saudi Arabia",4.22],["Emiratos Árabes","UAE",2.46],["Irak","Iraq",1.83],["Irán","Iran",1.6],["Kuwait","Kuwait",1.12],["Omán","Oman",0.87],["Estados Unidos","United States",0.85],["Otros","Other",3.68]],[["China","China",7.91],["Corea del Sur","South Korea",2.44],["Japón","Japan",2.11],["Resto de Asia y Oceanía","Rest of Asia and Oceania",1.53],["Singapur","Singapore",0.83],["Taiwán","Taiwan",0.76],["Tailandia","Thailand",0.7],["Otros","Other",0.35]]],["Buena Esperanza","Good Hope",[["Estados Unidos","United States",1.39],["Brasil","Brazil",1.07],["Angola","Angola",0.77],["Resto de África","Rest of Africa",0.74],["Resto de América","Rest of Americas",0.68],["Irak","Iraq",0.42],["Nigeria","Nigeria",0.38],["Otros","Other",0.67]],[["China","China",2.52],["India","India",0.83],["Corea del Sur","South Korea",0.72],["Europa","Europe",0.49],["Resto de Asia y Oceanía","Rest of Asia and Oceania",0.48],["Taiwán","Taiwan",0.26],["Indonesia","Indonesia",0.2],["Otros","Other",0.62]]],["Suez y SUMED","Suez and SUMED",[["Rusia","Russia",1.71],["Arabia Saudita","Saudi Arabia",0.64],["Kazajistán","Kazakhstan",0.15],["Egipto","Egypt",0.15],["Irak","Iraq",0.1],["Resto de África","Rest of Africa",0.03],["Resto de Medio Oriente","Rest of Middle East",0.01],["Otros","Other",0.02]],[["India","India",1.65],["Resto de Europa","Rest of Europe",0.39],["Polonia","Poland",0.21],["Italia","Italy",0.17],["China","China",0.14],["América","Americas",0.1],["Resto de Asia y Oceanía","Rest of Asia and Oceania",0.08],["Otros","Other",0.07]]],["Estrechos daneses","Danish Straits",[["Rusia","Russia",1.36],["Noruega","Norway",0.53],["Egipto","Egypt",0.3],["Reino Unido","United Kingdom",0.13],["Guyana","Guyana",0.07],["Estados Unidos","United States",0.07],["Otros","Other",0.23]],[["India","India",1.07],["Polonia","Poland",0.71],["Turquía","Türkiye",0.24],["Resto de Europa","Rest of Europe",0.23],["Finlandia","Finland",0.22],["Alemania","Germany",0.12],["China","China",0.04],["Otros","Other",0.05]]],["Estrechos turcos","Turkish Straits",[["Kazajistán","Kazakhstan",1.5],["Rusia","Russia",0.48],["Otros","Other",0.19]],[["India","India",0.5],["Italia","Italy",0.43],["Países Bajos","Netherlands",0.24],["Resto de Europa","Rest of Europe",0.23],["Turquía","Türkiye",0.2],["Francia","France",0.14],["China","China",0.13],["Otros","Other",0.3]]],["Suma de los pasos","Sum of all chokepoints",[["Malaca","Malacca",23.2],["Ormuz","Hormuz",20.9],["Cabo de Buena Esperanza","Cape of Good Hope",9.1],["Suez","Suez",4.9],["Estrechos daneses","Danish Straits",4.9],["Bab el-Mandeb","Bab el-Mandeb",4.2],["Estrechos turcos","Turkish Straits",3.7],["Panamá","Panama",2.3]],[["Malaca","Malacca",23.2],["Ormuz","Hormuz",20.9],["Cabo de Buena Esperanza","Cape of Good Hope",9.1],["Suez","Suez",4.9],["Estrechos daneses","Danish Straits",4.9],["Bab el-Mandeb","Bab el-Mandeb",4.2],["Estrechos turcos","Turkish Straits",3.7],["Panamá","Panama",2.3]]]],q=es?0:1;
  c.innerHTML='<label for="paso-sel">'+(es?'Elige un paso':'Choose a chokepoint')+'</label><select id="paso-sel"></select><svg viewBox="-425 -455 850 910" role="img"></svg><p class="res" aria-live="polite"></p>';
  var S=c.querySelector('select'),svg=c.querySelector('svg');
  D.forEach(function(d,i){var o=document.createElement('option');o.value=i;o.textContent=d[q];S.appendChild(o)});
  var n=function(v,d){v=v.toFixed(d);return es?v.replace('.',','):v};
  function rep(L,w,g){var t=L.reduce(function(a,r){return a+r[2]},0),x=-w/2;return L.map(function(r){var k=(w-g*(L.length-1))*r[2]/t,o=[x,x+k];x+=k+g;return o})}
  function partir(s){var o=[''];s.split(' ').forEach(function(p){var u=o.length-1;if((o[u]+' '+p).trim().length<=11)o[u]=(o[u]+' '+p).trim();else o.push(p)});return o.filter(Boolean)}
  function dib(){var d=D[S.value],h='';
    [[d[2],-1,'#16a34a','#4ade80'],[d[3],1,'#dc2626','#fca5a5']].forEach(function(z){var L=z[0],s=z[1],A=rep(L,720,18),B=rep(L,302,0),t=L.reduce(function(a,r){return a+r[2]},0),y0=320*s,y1=20*s,a=y0+.42*(y1-y0),b=y0+.74*(y1-y0);
      L.forEach(function(r,i){var p=A[i],g=B[i];h+='<path d="M'+p[0]+' '+y0+'C'+p[0]+' '+a+' '+g[0]+' '+b+' '+g[0]+' '+y1+'L'+g[1]+' '+y1+'C'+g[1]+' '+b+' '+p[1]+' '+a+' '+p[1]+' '+y0+'Z" fill="'+z[2]+'" stroke="'+z[3]+'" stroke-width=".7"><title>'+r[q]+': '+n(r[2],2)+(es?' millones de barriles diarios, ':' million barrels a day, ')+n(100*r[2]/t,0)+'%</title></path>'});
      var X=A.map(function(p){return(p[0]+p[1])/2});for(var k=0;k<200;k++)for(var i=0;i<X.length-1;i++){var f=(88-X[i+1]+X[i])/2;if(f>0){X[i]-=f;X[i+1]+=f}}
      var der=X[X.length-1]-385;if(der>0)X=X.map(function(x,i){return x-der*i/(X.length-1)});
      L.forEach(function(r,i){var P=partir(r[q]),m=P.length;h+='<text x="'+X[i]+'" y="'+(s<0?y0-12:y0+24)+'" font-size="19" font-weight="700" fill="#fff">'+n(100*r[2]/t,0)+'%</text>';
        P.forEach(function(l,j){h+='<text x="'+X[i]+'" y="'+(s<0?y0-36-(m-1-j)*16:y0+44+j*16)+'" font-size="14.5" fill="#f2f2f2">'+l+'</text>'})})});
    h+='<text y="6" font-size="19" font-weight="700" fill="#fff">'+d[q]+'</text>';svg.innerHTML=h;svg.setAttribute('aria-label',d[q]);
    var T=d[2].reduce(function(a,r){return a+r[2]},0),u=+S.value===D.length-1;
    c.querySelector('.res').textContent=u?(es?'Los '+n(T,1)+' millones de barriles que suman estos pasos no existen: el que cruza varios se cuenta varias veces.':'The '+n(T,1)+' million barrels these chokepoints add up to do not exist: a barrel crossing several is counted several times.'):(es?n(T,1)+' millones de barriles diarios de crudo y condensado. Primer semestre de 2025. Fuente: EIA.':n(T,1)+' million barrels a day of crude oil and condensate. First half of 2025. Source: EIA.')}
  S.addEventListener('change',dib);dib()})}
function red(){var L=[].slice.call(document.querySelectorAll('.red-viva')).filter(function(c){return !c.children.length});if(!L.length)return;
  var c=L[0];c.innerHTML='<div class="barra"><span><label for="red-b">'+(es?'Buscar fondo':'Find a fund')+'</label><input id="red-b" type="search" list="red-l" autocomplete="off" placeholder="G01-04"><datalist id="red-l"></datalist></span><span><label for="red-sel">'+(es?'Administradora':'Manager')+'</label><select id="red-sel"></select></span><span class="bot"><button type="button" data-z="1.5" aria-label="'+(es?'Acercar':'Zoom in')+'">+</button><button type="button" data-z=".667" aria-label="'+(es?'Alejar':'Zoom out')+'">−</button><button type="button" data-z="0">'+(es?'Volver al inicio':'Reset')+'</button></span></div><label class="cual"><input type="checkbox"> '+(es?'Cuarenta colores, uno por administradora, como en el original':'Forty colours, one per manager, as in the original')+'</label><canvas tabindex="0" role="img" aria-label="'+(es?'Red de fondos simulada':'Simulated fund network')+'"></canvas><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap14':'ch14')+'-red.js').then(function(){
    var N=RED.n.map(function(n){return n.slice()}),E=RED.e,S=c.querySelector('select'),Q=c.querySelector('#red-b'),C=c.querySelector('.cual input'),cv=c.querySelector('canvas'),x=cv.getContext('2d'),res=c.querySelector('.res'),foco=-1,W,H,k,k0,ox,oy,z=1;
    var T=es?['fondo mutuo','fondo de inversión','fondo privado']:['mutual fund','investment fund','private fund'];
    var A={},I={};N.forEach(function(n,i){if(n[1])A[n[1]]=1;I[n[0].toUpperCase()]=i;var o=document.createElement('option');o.value=n[0];c.querySelector('datalist').appendChild(o)});
    [''].concat(Object.keys(A).sort()).forEach(function(a){var o=document.createElement('option');o.value=a;o.textContent=a||(es?'Todas':'All');S.appendChild(o)});
    var xs=N.map(function(n){return n[3]}),ys=N.map(function(n){return n[4]}),mx=Math.min.apply(0,xs),Mx=Math.max.apply(0,xs),my=Math.min.apply(0,ys),My=Math.max.apply(0,ys);
    function px(n){return ox+(n[3]-mx)*k}function py(n){return oy+(n[4]-my)*k}
    function radio(n){return (1.6+Math.sqrt(n[5])*1.2)*Math.max(.8,W/700)*Math.sqrt(z)}
    function centrar(){z=1;k=k0;ox=(W-k*(Mx-mx))/2;oy=(H-k*(My-my))/2;cv.style.touchAction='auto'}
    function medir(){W=cv.clientWidth;H=W*1.02;var r=window.devicePixelRatio||1;cv.width=W*r;cv.height=H*r;cv.style.height=H+'px';x.setTransform(r,0,0,r,0,0);k0=Math.min((W-24)/(Mx-mx),(H-24)/(My-my));centrar()}
    function zoom(f,X,Y){var z1=Math.max(1,Math.min(12,z*f));if(z1===1&&f<1){centrar();return dib()}var q=z1/z;ox=X-(X-ox)*q;oy=Y-(Y-oy)*q;k*=q;z=z1;cv.style.touchAction='none';dib()}
    function punta(X,Y,g,t){x.beginPath();x.moveTo(X,Y);x.lineTo(X-t*Math.cos(g-.4),Y-t*Math.sin(g-.4));x.lineTo(X-t*Math.cos(g+.4),Y-t*Math.sin(g+.4));x.fill()}
    function dib(){var a=S.value,on={},col=C.checked?7:6;x.globalAlpha=1;x.fillStyle=C.checked?'#eeeeff':'#fff';x.fillRect(0,0,W,H);
      if(foco>=0){on[foco]=1;E.forEach(function(e){if(e[0]===foco)on[e[1]]=1;if(e[1]===foco)on[e[0]]=1})}
      else if(a)N.forEach(function(n,i){if(n[1]===a)on[i]=1});
      var todo=foco<0&&!a;
      E.forEach(function(e){var p=N[e[0]],q=N[e[1]],v=foco>=0?(e[0]===foco||e[1]===foco):(a?(on[e[0]]||on[e[1]]):true),X=px(q),Y=py(q);
        x.globalAlpha=todo?(C.checked?.6:.35):(v?.8:.05);x.fillStyle=x.strokeStyle=foco>=0&&v?(e[0]===foco?'#d43d51':'#257de0'):p[col];
        x.lineWidth=(foco>=0&&v?.8+e[2]/6:.4+e[2]/18)*Math.min(2,Math.sqrt(z));
        var a1=(px(p)+X)/2+(Y-py(p))*.12,b1=(py(p)+Y)/2-(X-px(p))*.12,g=Math.atan2(Y-b1,X-a1),r=radio(q);x.beginPath();x.moveTo(px(p),py(p));x.quadraticCurveTo(a1,b1,X-r*Math.cos(g),Y-r*Math.sin(g));x.stroke();
        if(v)punta(X-r*Math.cos(g),Y-r*Math.sin(g),g,(todo?3:6)*Math.min(2,Math.sqrt(z))+x.lineWidth)});
      N.forEach(function(n,i){var r=radio(n),X=px(n),Y=py(n);if(X<-20||Y<-20||X>W+20||Y>H+20)return;x.globalAlpha=todo||on[i]?1:.13;x.fillStyle=n[col];x.beginPath();
        if(n[2]===0)x.arc(X,Y,r,0,7);else if(n[2]===1)x.rect(X-r,Y-r,2*r,2*r);else{x.moveTo(X,Y-r*1.5);x.lineTo(X+r*1.5,Y);x.lineTo(X,Y+r*1.5);x.lineTo(X-r*1.5,Y);x.closePath()}x.fill();
        x.lineWidth=i===foco?2.5:.5;x.strokeStyle='#333';if(i===foco||C.checked)x.stroke()});
      x.globalAlpha=1;x.textAlign='center';x.textBaseline='top';x.lineJoin='round';
      N.forEach(function(n,i){var v=foco>=0?on[i]:(a?on[i]&&z>=1.5:z>=(W<500?5:3));if(!v)return;var X=px(n),Y=py(n)+radio(n)+2;if(X<0||Y<0||X>W||Y>H)return;
        x.font=(i===foco?'700 13px':'11px')+' Inter,sans-serif';x.strokeStyle='rgba(255,255,255,.9)';x.lineWidth=3;x.strokeText(n[0],X,Y);x.fillStyle='#191919';x.fillText(n[0],X,Y)});
      if(foco>=0){var n=N[foco],s=E.filter(function(e){return e[0]===foco}),q=E.filter(function(e){return e[1]===foco}).length,f1=function(v){v=v.toFixed(1);return (es?v.replace('.',','):v)+'%'};s.sort(function(a,b){return b[2]-a[2]});
        var l=s.slice(0,5).map(function(e){return N[e[1]][0]+' ('+f1(e[2])+')'}).join(', '),t=s.reduce(function(u,e){return u+e[2]},0);
        res.textContent=n[0]+', '+T[n[2]]+'. '+(es?'Recibe de '+q+(q===1?' fondo':' fondos')+' (azul). Invierte en '+s.length+' (rojo)'+(l?', '+f1(t)+' de su cartera: '+l:'')+(s.length>5?' y otros.':'.'):'Receives from '+q+(q===1?' fund':' funds')+' (blue). Invests in '+s.length+' (red)'+(l?', '+f1(t)+' of its portfolio: '+l:'')+(s.length>5?' and others.':'.'))}
      else if(a){var m=N.filter(function(n){return n[1]===a}).length,d=E.filter(function(e){return N[e[0]][1]===a}),y=d.filter(function(e){return N[e[1]][1]===a}).length;
        res.textContent=es?a+': '+m+' fondos. De sus '+d.length+' inversiones en otros fondos, '+y+' quedan en la misma administradora.':a+': '+m+' funds. Of its '+d.length+' holdings in other funds, '+y+' stay with the same manager.'}
      else res.textContent=es?'659 fondos y 1.500 inversiones. Al acercarte aparecen los nombres. Red simulada.':'659 funds and 1,500 holdings. Names appear as you zoom in. Simulated network.'}
    function cerca(X,Y){var m=196,i0=-1;N.forEach(function(n,i){var d=Math.pow(px(n)-X,2)+Math.pow(py(n)-Y,2);if(d<m){m=d;i0=i}});return i0}
    function elegir(i){foco=i;Q.value=i>=0?N[i][0]:'';if(i>=0)S.value='';dib()}
    var P={},ag=-1,mov=0,sep=0;function pos(e){var b=cv.getBoundingClientRect();return [e.clientX-b.left,e.clientY-b.top]}
    cv.addEventListener('pointerdown',function(e){var p=pos(e);P[e.pointerId]=p;mov=0;sep=0;ag=e.pointerType==='touch'&&z===1?-1:cerca(p[0],p[1]);if(e.pointerType!=='touch'||z>1)cv.setPointerCapture(e.pointerId)});
    cv.addEventListener('pointermove',function(e){var p=pos(e),o=P[e.pointerId];if(!o){cv.style.cursor=cerca(p[0],p[1])>=0?'pointer':(z>1?'grab':'default');return}
      var K=Object.keys(P),dx=p[0]-o[0],dy=p[1]-o[1];mov+=Math.abs(dx)+Math.abs(dy);P[e.pointerId]=p;if(mov<5)return;
      if(K.length===2){var u=P[K[0]],v=P[K[1]],s=Math.hypot(u[0]-v[0],u[1]-v[1]);if(sep)zoom(s/sep,(u[0]+v[0])/2,(u[1]+v[1])/2);sep=s;return}
      if(ag>=0){N[ag][3]+=dx/k;N[ag][4]+=dy/k;dib()}else if(z>1){ox+=dx;oy+=dy;dib()}});
    function fin(e){var o=P[e.pointerId];delete P[e.pointerId];if(e.type==='pointerup'&&o&&mov<5)elegir(cerca(o[0],o[1]));ag=-1}
    cv.addEventListener('pointerup',fin);cv.addEventListener('pointercancel',fin);
    cv.addEventListener('wheel',function(e){if(!e.ctrlKey&&z===1&&e.deltaY>0)return;if(!e.ctrlKey&&!e.shiftKey&&document.activeElement!==cv)return;e.preventDefault();var p=pos(e);zoom(e.deltaY<0?1.2:1/1.2,p[0],p[1])},{passive:false});
    [].forEach.call(c.querySelectorAll('button'),function(b){b.addEventListener('click',function(){var f=+b.dataset.z;if(!f){N.forEach(function(n,i){n[3]=RED.n[i][3];n[4]=RED.n[i][4]});S.value='';centrar();return elegir(-1)}var n=N[foco];n?zoom(f,px(n),py(n)):zoom(f,W/2,H/2)})});
    function buscar(){var i=I[Q.value.trim().toUpperCase()];if(i!==undefined){foco=i;S.value='';dib()}else if(!Q.value&&foco>=0)elegir(-1)}
    Q.addEventListener('input',buscar);Q.addEventListener('change',function(){buscar();if(Q.value&&I[Q.value.trim().toUpperCase()]===undefined)res.textContent=es?'No hay un fondo con ese nombre. Prueba con G01-04.':'No fund has that name. Try G01-04.'});
    S.addEventListener('change',function(){foco=-1;Q.value='';dib()});C.addEventListener('change',dib);
    window.addEventListener('resize',function(){if(cv.isConnected&&cv.clientWidth!==W){medir();dib()}});medir();dib()
  }).catch(function(){c.textContent=''})}
function anios(){var L=[].slice.call(document.querySelectorAll('.anio-vivo')).filter(function(c){return !c.children.length});if(!L.length)return;
  var c=L[0];c.innerHTML='<label for="anio-sel">'+(es?'Año destacado':'Highlighted year')+'</label><select id="anio-sel"></select> <button type="button">'+(es?'Dibujar día por día':'Draw day by day')+'</button><canvas role="img" aria-label="'+(es?'Variación del Brent en cada año':'Change in Brent in each year')+'"></canvas><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap15':'ch15')+'-anios.js').then(function(){
    var D=ANIOS,S=c.querySelector('select'),B=c.querySelector('button'),cv=c.querySelector('canvas'),x=cv.getContext('2d'),res=c.querySelector('.res'),K=Object.keys(D).sort(),W,H,t=0;
    K.slice().reverse().forEach(function(a){var o=document.createElement('option');o.value=o.textContent=a;S.appendChild(o)});
    function n(v){v=v.toFixed(1);return (v>0?'+':'')+(es?v.replace('.',','):v).replace('-','−')+'%'}
    function X(i){return 44+(W-54)*i/261}function Y(v){return 12+(H-24)*(158-v)/250}
    function lin(d,m){x.beginPath();for(var i=0;i<m;i++)i?x.lineTo(X(i+1),Y(d[i])):x.moveTo(X(1),Y(d[0]));x.stroke()}
    function medir(){W=cv.clientWidth;H=Math.max(260,W*.6);var r=window.devicePixelRatio||1;cv.width=W*r;cv.height=H*r;cv.style.height=H+'px';x.setTransform(r,0,0,r,0,0)}
    function dib(m){var a=S.value,d=D[a];m=m||d.length;x.globalAlpha=1;x.fillStyle='#000';x.fillRect(0,0,W,H);x.font='12px Inter,sans-serif';x.textAlign='right';x.textBaseline='middle';
      [-50,0,50,100,150].forEach(function(v){x.globalAlpha=v?.12:.6;x.strokeStyle='#fff';x.lineWidth=1;x.beginPath();x.moveTo(44,Y(v));x.lineTo(W-6,Y(v));x.stroke();x.globalAlpha=1;x.fillStyle='#c8c8c8';x.fillText((v<0?'−'+-v:v)+'%',38,Y(v))});
      x.globalAlpha=.24;x.lineWidth=1;K.forEach(function(k){if(k!==a)lin(D[k],D[k].length)});
      x.globalAlpha=1;x.strokeStyle='#ffb000';x.lineWidth=2.6;x.lineJoin='round';lin(d,m);x.fillStyle='#ffb000';x.beginPath();x.arc(X(m),Y(d[m-1]),4,0,7);x.fill();
      if(m===d.length){var u=d[m-1],p=1+K.filter(function(k){return D[k][D[k].length-1]>u}).length,M=Math.max.apply(0,d),q=Math.min.apply(0,d),fin=a==='2026'?(es?' al 22 de diciembre':' to 22 December'):'';
        res.textContent=es?a+': '+n(u)+fin+', lugar '+p+' de '+K.length+' por variación final. Máximo '+n(M)+', mínimo '+n(q)+'.':a+': '+n(u)+fin+', ranked '+p+' of '+K.length+' by final change. High '+n(M)+', low '+n(q)+'.'}
      else res.textContent=(es?'Día ':'Day ')+m+': '+n(d[m-1])}
    function correr(){clearInterval(t);res.setAttribute('aria-live','off');var m=1,N=D[S.value].length;t=setInterval(function(){m=Math.min(N,m+2);if(!cv.isConnected||m>=N){clearInterval(t);res.setAttribute('aria-live','polite')}if(cv.isConnected)dib(m)},40)}
    B.addEventListener('click',correr);S.addEventListener('change',function(){clearInterval(t);dib()});
    window.addEventListener('resize',function(){if(cv.isConnected&&cv.clientWidth!==W){clearInterval(t);medir();dib()}});medir();dib()
  }).catch(function(){c.textContent=''})}
function curva(){var L=[].slice.call(document.querySelectorAll('.curva-viva')).filter(function(c){return !c.children.length});if(!L.length)return;
  var c=L[0],op=function(a){return a.map(function(o){return '<option value="'+o[0]+'">'+o[1]+'</option>'}).join('')};
  c.innerHTML='<label for="curva-mes">'+(es?'Mes ':'Month ')+'<output>209</output></label><input id="curva-mes" type="range" min="1" max="240" value="209"><div class="barra"><button type="button">'+(es?'Ver la película':'Play the film')+'</button><span><label for="curva-mod">'+(es?'Modelo':'Model')+'</label><select id="curva-mod">'+op([['b','Nelson-Siegel'],['k',es?'Con filtro de Kalman':'With Kalman filter'],['s','Svensson'],['p','Spline']])+'</select></span><span><label for="curva-com">'+(es?'Comparar con':'Compare with')+'</label><select id="curva-com">'+op(es?[[0,'Nada'],[1,'Un mes antes'],[3,'Tres meses antes'],[12,'Un año antes']]:[[0,'Nothing'],[1,'One month before'],[3,'Three months before'],[12,'A year before']])+'</select></span><label class="pro"><input type="checkbox"> '+(es?'Proyectar 1, 3, 6 y 12 meses':'Project 1, 3, 6 and 12 months')+'</label></div><div class="dos"><canvas role="img" aria-label="'+(es?'Curva de tasas del mes elegido':'Yield curve of the chosen month')+'"></canvas><canvas role="img" aria-label="'+(es?'Curva forward del mes elegido':'Forward curve of the chosen month')+'"></canvas></div><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap16':'ch16')+'-curva.js').then(function(){
    var P=[1,3,6,12,24,36,48,60,120],I=c.querySelector('input'),B=c.querySelector('button'),O=c.querySelector('output'),MO=c.querySelector('#curva-mod'),CO=c.querySelector('#curva-com'),PR=c.querySelector('.pro input'),V=[].slice.call(c.querySelectorAll('canvas')),res=c.querySelector('.res'),x,W,H,t=0;
    var HC=[[1,'#ffb000'],[3,'#ff6b6b'],[6,'#c792ea'],[12,'#7ae582']];
    function n(v,d){v=v.toFixed(d);return (es?v.replace('.',','):v).replace('-','−')}
    function X(p){return 28+(W-40)*p/120}var lo=0,hi=10;function Y(v){return 24+(H-58)*(hi-v)/(hi-lo)}
    function ns(b,p){var z=.0609*p,e=Math.exp(-z),s=(1-e)/z,f=b[0]+b[1]*e+b[2]*z*e,r=b[0]+b[1]*s+b[2]*(s-e);if(b.length>3){z=.2*p;e=Math.exp(-z);r+=b[3]*((1-e)/z-e);f+=b[3]*z*e}return [r,f]}
    function spl(y){var m=9,h=[],a=[],l=[1],u=[0],z=[0],M=[],i;for(i=0;i<8;i++)h[i]=P[i+1]-P[i];for(i=1;i<8;i++){a[i]=3*((y[i+1]-y[i])/h[i]-(y[i]-y[i-1])/h[i-1]);l[i]=2*(P[i+1]-P[i-1])-h[i-1]*u[i-1];u[i]=h[i]/l[i];z[i]=(a[i]-h[i-1]*z[i-1])/l[i]}M[8]=0;for(i=7;i>=0;i--)M[i]=z[i]-(u[i]||0)*M[i+1];
      return function(p){var i=0;while(i<7&&p>P[i+1])i++;var d=(M[i+1]-M[i])/(3*h[i]),b=(y[i+1]-y[i])/h[i]-h[i]*(M[i+1]+2*M[i])/3,q=p-P[i],r=y[i]+b*q+M[i]*q*q+d*q*q*q;return [r,r+p*(b+2*M[i]*q+3*d*q*q)]}}
    function fun(m){var k=MO.value;if(k==='p')return spl(CURVA.y[m-1]);var b=CURVA[k][m-1];return function(p){return ns(b,p)}}
    function lin(f,j){x.beginPath();for(var p=1;p<=120;p++){var v=Y(f(p)[j]);p>1?x.lineTo(X(p),v):x.moveTo(X(p),v)}x.stroke()}
    function medir(){W=V[0].clientWidth;H=Math.max(250,Math.min(330,W*.8));var r=window.devicePixelRatio||1;V.forEach(function(v){v.width=W*r;v.height=H*r;v.style.height=H+'px';v.getContext('2d').setTransform(r,0,0,r,0,0)})}
    function dib(){var m=+I.value,y=CURVA.y[m-1],d=y[8]-y[0],q=+CO.value,f=fun(m),pro=PR.checked&&MO.value!=='p'&&MO.value!=='s';var es2=pro&&!t,mi=Math.min.apply(0,y),ma=Math.max.apply(0,y);lo=es2?Math.max(0,Math.floor(mi-.8)):0;hi=es2?Math.ceil(ma+.6):10;var mar=[];for(var a=lo;a<=hi;a+=es2&&hi-lo<5?.5:(es2?1:2))mar.push(a);O.textContent=m;PR.disabled=MO.value==='p'||MO.value==='s';
      V.forEach(function(cv,j){x=cv.getContext('2d');x.globalAlpha=1;x.setLineDash([]);x.fillStyle='#0b0d11';x.fillRect(0,0,W,H);x.font='600 12px Inter,sans-serif';x.textBaseline='middle';x.textAlign='left';x.fillStyle='#f2f2f2';x.fillText(j?(es?'Tasa forward, %':'Forward rate, %'):(es?'Tasa según el plazo, %':'Rate by maturity, %'),6,11);x.font='12px Inter,sans-serif';x.lineWidth=1;
        mar.forEach(function(v){x.strokeStyle='#22262e';x.beginPath();x.moveTo(28,Y(v));x.lineTo(W-6,Y(v));x.stroke();x.fillStyle='#b8b8b8';x.textAlign='right';x.fillText(v%1?n(v,1):v,22,Y(v))});
        x.textAlign='center';[1,24,60,120].forEach(function(p){x.fillText(p,Math.min(X(p),W-12),H-22)});x.fillText(j?(es?'meses hacia adelante':'months ahead'):(es?'plazo en meses':'maturity in months'),X(60),H-7);
        if(!q&&!pro){x.strokeStyle='#ffb000';x.lineWidth=1.2;for(var k=Math.max(1,m-12);k<m;k++){x.globalAlpha=.06+.3*(k-m+12)/12;lin(fun(k),j)}}
        x.globalAlpha=1;if(q&&m>q){x.lineWidth=2;x.strokeStyle=x.fillStyle='#4fa8ff';lin(fun(m-q),j);if(!j)P.forEach(function(p,i){x.beginPath();x.arc(X(p),Y(CURVA.y[m-q-1][i]),2.6,0,7);x.fill()})}
        if(pro){x.setLineDash([6,4]);x.lineWidth=1.8;HC.forEach(function(h){var b=CURVA[MO.value][m-1].slice();for(var s=0;s<h[0];s++)b=b.map(function(v,i){return CURVA.c[i]+CURVA.f[i]*v});x.strokeStyle=h[1];lin(function(p){return ns(b,p)},j)});x.setLineDash([]);
          x.textAlign='right';HC.forEach(function(h,i){x.fillStyle=h[1];x.fillText('+'+h[0]+'M',W-10-(3-i)*42,H-44)})}
        x.lineWidth=2.8;x.strokeStyle=x.fillStyle=pro?'#35c2ff':(d<0?'#f2f2f2':'#ffb000');lin(f,j);if(!j)P.forEach(function(p,i){x.beginPath();x.arc(X(p),Y(y[i]),4,0,7);x.fill()})});
      var s=(es?'A 1 mes: '+n(y[0],2)+'%. A 10 años: '+n(y[8],2)+'%. '+(d<0?'La curva está al revés':'La curva sube')+', '+n(Math.abs(d),2)+' puntos.':'1 month: '+n(y[0],2)+'%. 10 years: '+n(y[8],2)+'%. '+(d<0?'The curve is inverted':'The curve slopes up')+', '+n(Math.abs(d),2)+' points.');
      if(q){if(m>q){var o=CURVA.y[m-q-1],g=function(v){return (v>0?'+':'')+n(v,2)};s+=es?' Desde el mes '+(m-q)+' (azul): '+g(y[0]-o[0])+' a 1 mes y '+g(y[8]-o[8])+' a 10 años.':' Since month '+(m-q)+' (blue): '+g(y[0]-o[0])+' at 1 month and '+g(y[8]-o[8])+' at 10 years.'}else s+=es?' No hay datos tan atrás.':' There are no data that far back.'}
      if(pro){var b=CURVA[MO.value][m-1].slice();for(var u=0;u<12;u++)b=b.map(function(v,i){return CURVA.c[i]+CURVA.f[i]*v});s+=es?' Proyección a un año: '+n(ns(b,1)[0],2)+'% a 1 mes y '+n(ns(b,120)[0],2)+'% a 10 años.':' One-year projection: '+n(ns(b,1)[0],2)+'% at 1 month and '+n(ns(b,120)[0],2)+'% at 10 years.'}
      res.textContent=s+(es?' Datos simulados.':' Simulated data.')}
    function parar(){clearInterval(t);t=0;B.textContent=es?'Ver la película':'Play the film';res.setAttribute('aria-live','polite')}
    B.addEventListener('click',function(){if(t)return parar();if(+I.value>=240)I.value=1;B.textContent=es?'Pausa':'Pause';res.setAttribute('aria-live','off');t=setInterval(function(){if(!cv0())return clearInterval(t);I.value=+I.value+1;dib();if(+I.value>=240)parar()},90)});
    function cv0(){return V[0].isConnected}
    I.addEventListener('input',function(){if(t)parar();dib()});[MO,CO,PR].forEach(function(e){e.addEventListener('change',dib)});
    window.addEventListener('resize',function(){if(cv0()&&V[0].clientWidth!==W){medir();dib()}});medir();dib()
  }).catch(function(){c.textContent=''})}
function mapa(){var L=[].slice.call(document.querySelectorAll('.mapa-vivo')).filter(function(c){return !c.children.length});if(!L.length)return;
  var c=L[0];c.innerHTML='<div class="barra"></div><label for="mapa-b">'+(es?'Buscar empresa o código':'Search company or code')+'</label><input id="mapa-b" type="search" autocomplete="off" placeholder="TEC1"> <button type="button" class="volver" hidden>'+(es?'Ver toda la bolsa':'See the whole market')+'</button><svg role="group" aria-label="'+(es?'Mapa de la bolsa simulada':'Map of the simulated market')+'"></svg><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap17':'ch17')+'-mapa.js').then(function(){
    var E=BOLSA.e,C=BOLSA.c,V=es?['Peso','1 día','Este año','1 año','5 años','10 años']:['Weight','1 day','This year','1 year','5 years','10 years'],T=[0,3,40,60,150,300],k=1,zona='',W=0,svg=c.querySelector('svg'),res=c.querySelector('.res'),I=c.querySelector('input'),vol=c.querySelector('.volver'),bar=c.querySelector('.barra');
    function n(v,d){v=v.toFixed(d);return (es?v.replace('.',','):v).replace('-','−')}
    function sg(v){return (v>0?'+':'')+n(v,1)+'%'}
    function cuadrar(a,x,y,w,h){var s=a.reduce(function(p,q){return p+q},0),o=[],i=0;a=a.map(function(v){return v/s*w*h});
      while(i<a.length){var l=Math.min(w,h),f=function(m){var r=a.slice(i,m),t=r.reduce(function(p,q){return p+q},0);return [Math.max(l*l*r[0]/t/t,t*t/(l*l*r[r.length-1])),t]},j=i+1;
        while(j<a.length&&f(j+1)[0]<=f(j)[0])j++;var g=f(j)[1]/l,p=0;for(;i<j;i++){var z=a[i]/g;o.push(w>=h?[x,y+p,g,z]:[x+p,y,z,g]);p+=z}if(w>=h){x+=g;w-=g}else{y+=g;h-=g}}return o}
    function anidar(d,q,b,fr,o){var m={},N=[];d.forEach(function(e){var z=e[q[0]];if(!m[z]){m[z]=[];N.push(z)}m[z].push(e)});
      var s=function(z){return m[z].reduce(function(p,e){return p+e[4]},0)};N.sort(function(p,r){return s(r)-s(p)});
      cuadrar(N.map(s),b[0],b[1],b[2],b[3]).forEach(function(r,i){o.push({q:q[0],z:N[i],s:s(N[i]),r:r,e:m[N[i]][0]});if(q.length>1){var f=Math.min(fr[0],r[3]/3);anidar(m[N[i]],q.slice(1),[r[0],r[1]+f,r[2],r[3]-f],fr.slice(1),o)}});return o}
    function color(v,t){if(v===null)return[86,93,104];var f=.3+.7*Math.min(Math.abs(v)/t,1),p=v>0?[0,255,102]:[255,38,38];return p.map(function(x){return Math.round(f*x+(1-f)*11)})}
    function hex(h){return[1,3,5].map(function(i){return parseInt(h.substr(i,2),16)})}
    function esc(t){return t.replace(/&/g,'&amp;')}
    function decir(e){var v=e[4+k];res.textContent=e[0]+', '+e[1]+' ('+e[2]+', '+e[3]+'). '+(es?'Peso ':'Weight ')+n(e[4],2)+'%. '+[1,2,3,4,5].map(function(i){return V[i]+': '+(e[4+i]===null?(es?'no existía':'did not exist'):sg(e[4+i]))}).join('. ')+'.'}
    function resumen(){var d=E.filter(function(e){return !zona||e[2]===zona}),p=0,q=0,u=0,m=0;if(!k){res.textContent=(zona||(es?'Toda la bolsa':'The whole market'))+': '+d.length+(es?' empresas, ':' companies, ')+n(d.reduce(function(a,e){return a+e[4]},0),1)+(es?'% del índice.':'% of the index.')+(es?' Datos simulados.':' Simulated data.');return}
      d.forEach(function(e){var r=e[4+k];if(r===null)return;m++;if(r>0)u++;var b=e[4]/(1+r/100);p+=e[4];q+=b});
      res.textContent=(zona||(es?'Toda la bolsa':'The whole market'))+', '+V[k].toLowerCase()+': '+sg(100*(p/q-1))+'. '+(es?'Suben '+u+' de '+m+' empresas.':u+' of '+m+' companies rose.')+(k>3?(es?' Solo están las empresas que existen hoy.':' Only companies that exist today are here.'):'')+(es?' Datos simulados.':' Simulated data.')}
    function dib(){W=svg.clientWidth||svg.parentNode.clientWidth-28;var ch=W<560,H=Math.round(W*(ch?1.55:.64)),b=I.value.trim().toLowerCase(),h='';svg.setAttribute('viewBox','0 0 '+W+' '+H);svg.style.height=H+'px';
      var d=E.filter(function(e){return !zona||e[2]===zona});
      anidar(d,[2,3,0],[0,0,W,H],[ch?15:18,ch?0:12],[]).forEach(function(m){var r=m.r,x=r[0],y=r[1],w=r[2],a=r[3];
        if(m.q===0){var e=m.e,v=e[4+k],t=k?color(v,T[k]):hex(C[e[2]]),tin=(t[0]*.299+t[1]*.587+t[2]*.114)>105?'#0b0b0b':'#f2f2f2',ok=!b||e[0].toLowerCase()===b||(b.length>2&&e[1].toLowerCase().indexOf(b)>=0&&(!/\d$/.test(b)||e[1].toLowerCase()===b))||(!/\d/.test(b)&&e[0].toLowerCase().indexOf(b)===0),z=Math.min((w-6)/(.74*e[0].length),.4*a,26),q=k?(v===null?'':sg(v)):n(e[4],1)+'%',z2=Math.max(9,.62*z);
          h+='<g data-e="'+e[0]+'" opacity="'+(ok?1:.16)+'"><rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+a+'" fill="rgb('+t.join()+')" stroke="#0b0b0b"/>'+(z>=8?'<text x="'+(x+3)+'" y="'+(y+2+z)+'" font-size="'+z+'" font-weight="700" fill="'+tin+'">'+e[0]+'</text>'+(a>2.3*z+6&&.58*z2*q.length<w-5?'<text x="'+(x+3)+'" y="'+(y+5+z+z2)+'" font-size="'+z2+'" fill="'+tin+'">'+q+'</text>':''):'')+'</g>'}
        else{var s=m.q===2,z=s?(ch?11:12):9,tx=s?m.z+' '+n(m.s,0)+'%':m.z;if(!s&&ch)return;if(tx.length*z*.56>w){tx=s&&m.z.length*z*.56<w?m.z:'';}
          if(s)h+='<g data-s="'+esc(m.z)+'" tabindex="0" role="button" aria-label="'+(es?'Entrar en ':'Go inside ')+esc(m.z)+'"><rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+(ch?15:18)+'" fill="#0b0b0b"/>'+(tx?'<text x="'+(x+3)+'" y="'+(y+z+1)+'" font-size="'+z+'" font-weight="700" fill="#fff">'+esc(tx)+'</text>':'')+'</g>';
          else if(tx)h+='<text x="'+(x+3)+'" y="'+(y+9)+'" font-size="9" fill="#aab2bc">'+esc(tx)+'</text>'}});
      svg.innerHTML=h;vol.hidden=!zona;[].forEach.call(bar.children,function(x,i){x.setAttribute('aria-pressed',i===k)});var u=b&&E.filter(function(e){return e[0].toLowerCase()===b||e[1].toLowerCase()===b});if(u&&u.length)decir(u[0]);else resumen()}
    V.forEach(function(v,i){var x=document.createElement('button');x.type='button';x.textContent=v;x.addEventListener('click',function(){k=i;dib()});bar.appendChild(x)});
    function de(ev){var g=ev.target.closest&&ev.target.closest('[data-e]');return g&&E.filter(function(e){return e[0]===g.getAttribute('data-e')})[0]}
    function entrar(ev){var g=ev.target.closest&&ev.target.closest('[data-s]');if(g){zona=zona?'':g.getAttribute('data-s');dib();return}var e=de(ev);if(e)decir(e)}
    svg.addEventListener('click',entrar);svg.addEventListener('keydown',function(ev){if(ev.key==='Enter'||ev.key===' '){ev.preventDefault();entrar(ev)}});
    svg.addEventListener('mouseover',function(ev){var e=de(ev);if(e)decir(e)});svg.addEventListener('mouseleave',resumen);
    vol.addEventListener('click',function(){zona='';dib()});I.addEventListener('input',function(){if(I.value)zona='';dib()});
    window.addEventListener('resize',function(){if(svg.isConnected&&svg.clientWidth!==W)dib()});dib()
  }).catch(function(){c.textContent=''})}
function tablero(){var L=[].slice.call(document.querySelectorAll('.tablero-vivo')).filter(function(c){return !c.children.length});if(!L.length)return;
  var c=L[0];c.innerHTML='<button type="button">'+(es?'Dibujar 2026 día por día':'Draw 2026 day by day')+'</button><div class="cuatro"></div>';
  cargar('img/'+(es?'cap15':'ch15')+'-anios.js').then(function(){
    var LIM=[[-100,155],[-45,75],[-60,60],[-45,190]],P=[],t=0;
    function n(v){return (v>0?'+':'')+String(v).replace('-','−')+'%'}
    TABLERO.forEach(function(d,i){var b=document.createElement('div');b.innerHTML='<p class="tit"><strong></strong> <span></span></p><canvas role="img"></canvas><p class="res" aria-live="polite"></p>';
      var u=d[4][2026],v=u[u.length-1];b.querySelector('strong').textContent=d[0];b.querySelector('span').textContent=d[1]+'. '+(es?'Fuente: ':'Source: ')+d[2];
      c.querySelector('.cuatro').appendChild(b);var cv=b.querySelector('canvas'),x=cv.getContext('2d'),res=b.querySelector('.res'),W,H,K=Object.keys(d[4]),l=LIM[i];cv.setAttribute('aria-label',d[0]);
      function X(k){return 40+(W-46)*(k-1)/261}function Y(z){return 8+(H-26)*(l[1]-z)/(l[1]-l[0])}
      function lin(s,m){x.beginPath();for(var k=0;k<m;k++)k?x.lineTo(X(k+1),Y(s[k])):x.moveTo(X(1),Y(s[0]));x.stroke()}
      function medir(){W=cv.clientWidth;H=Math.max(200,W*.62);var r=window.devicePixelRatio||1;cv.width=W*r;cv.height=H*r;cv.style.height=H+'px';x.setTransform(r,0,0,r,0,0)}
      function base(){res.innerHTML='2026: <b style="color:'+(v>0?'#7dff9b':'#ff7070')+'">'+n(v)+'</b>. '+(es?'Mínimo ':'Low ')+n(d[3][0])+(es?', máximo ':', high ')+n(d[3][1])+'.'}
      function dib(m,sel,dia){m=m||u.length;x.globalAlpha=1;x.fillStyle='#000';x.fillRect(0,0,W,H);x.font='11px Inter,sans-serif';x.textAlign='right';x.textBaseline='middle';var pa=l[1]-l[0]>150?50:25;
        for(var z=Math.ceil(l[0]/pa)*pa;z<=l[1];z+=pa){x.strokeStyle='#fff';x.globalAlpha=z?.1:.6;x.lineWidth=1;x.beginPath();x.moveTo(40,Y(z));x.lineTo(W-6,Y(z));x.stroke();x.globalAlpha=1;x.fillStyle='#b8b8b8';x.fillText((z+'').replace('-','−')+'%',35,Y(z))}
        x.textAlign='center';[1,50,100,150,200,250].forEach(function(k){x.fillText(k,X(k),H-7)});
        x.save();x.beginPath();x.rect(38,4,W-38,H-20);x.clip();x.globalAlpha=.24;x.lineWidth=1;x.strokeStyle='#fff';K.forEach(function(k){if(k!=='2026')lin(d[4][k],d[4][k].length)});x.globalAlpha=1;x.lineJoin='round';
        x.strokeStyle='#ffd166';x.lineWidth=2.4;lin(u,m);if(sel&&sel!=='2026'){x.strokeStyle='#4cc3ff';x.lineWidth=2;lin(d[4][sel],d[4][sel].length)}
        if(sel){x.fillStyle=sel==='2026'?'#ffd166':'#4cc3ff';x.beginPath();x.arc(X(dia),Y(d[4][sel][dia-1]),4,0,7);x.fill()}x.restore()}
      function mira(e){var r=cv.getBoundingClientRect(),dia=Math.round(1+(e.clientX-r.left-40)*261/(W-46)),y=e.clientY-r.top,q=1e9,s='';K.forEach(function(k){var a=d[4][k][dia-1];if(a===undefined)return;var w=Math.abs(Y(a)-y);if(w<q){q=w;s=k}});
        if(q<24){dib(0,s,dia);res.textContent=s+(es?', día ':', day ')+dia+': '+n(d[4][s][dia-1])+(es?'. Al cierre: ':'. At the close: ')+n(d[4][s][d[4][s].length-1])+'.'}else{dib();base()}}
      cv.addEventListener('mousemove',function(e){if(!t)mira(e)});cv.addEventListener('click',function(e){if(!t)mira(e)});cv.addEventListener('mouseleave',function(){if(!t){dib();base()}});
      window.addEventListener('resize',function(){if(cv.isConnected&&cv.clientWidth!==W){medir();dib()}});medir();dib();base();P.push(dib)});
    c.querySelector('button').addEventListener('click',function(){clearInterval(t);var m=1;t=setInterval(function(){m=Math.min(m+2,248);P.forEach(function(f){f(m)});if(m>=248||!c.isConnected){clearInterval(t);t=0}},40)})
  }).catch(function(){c.textContent=''})}
function serie(){var L=[].slice.call(document.querySelectorAll('.serie-viva')).filter(function(c){return !c.children.length});if(!L.length)return;
  var c=L[0];c.innerHTML='<div class="barra"></div><svg class="gr" role="img" aria-label="'+(es?'Índice de incertidumbre simulado, tramo elegido':'Simulated uncertainty index, chosen span')+'"></svg><svg class="ti" tabindex="0" role="slider" aria-label="'+(es?'Tramo que se ve arriba. Flechas para moverlo':'Span shown above. Arrow keys move it')+'"></svg><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap13':'ch13')+'-serie.js').then(function(){
    var Y0=SERIE.y,E=SERIE.e,N=Y0.length,a=0,b=N,g=c.querySelector('.gr'),t=c.querySelector('.ti'),res=c.querySelector('.res'),W,m=null;
    function n(v){v=v.toFixed(2);return (es?v.replace('.',','):v).replace('-','−')}
    function anio(d){return (es?'año ':'year ')+(1+Math.floor((d-1)/365))}
    function camino(x,y,i,j,p){var o='';for(;i<j;i+=p)if(Y0[i]!==null)o+=(o?'L':'M')+x(i+1).toFixed(1)+' '+y(Y0[i]).toFixed(1);return o}
    function dib(){W=c.clientWidth-28;var H=Math.max(300,Math.min(400,W*.56)),h='',x=function(d){return 26+(W-34)*(d-1-a)/(b-a)},vis=E.filter(function(e){return e[0]>a&&e[0]<b}),fin=[],pos=[],cab=0;
      vis.forEach(function(e){var X=x(e[0]),w=e[1].length*6+10,k=0,ini=Math.min(Math.max(X-w/2,2),W-w-2);while(fin[k]!==undefined&&fin[k]>ini)k++;fin[k]=ini+w;pos.push([k,ini+w/2,X]);cab=Math.max(cab,k)});
      var ver=cab<9,top=ver?14+(cab+1)*15:16,mx=2.1,mn=-.6,y=function(v){return top+(H-top-22)*(mx-v)/(mx-mn)};
      g.setAttribute('viewBox','0 0 '+W+' '+H);g.style.height=H+'px';
      [[2830,2975,'#d9d9d9'],[2975,3230,'#bdbdbd']].forEach(function(z){var p=Math.max(z[0],a+1),q=Math.min(z[1],b);if(q>p)h+='<rect x="'+x(p)+'" width="'+(x(q)-x(p))+'" y="'+y(mx)+'" height="'+(y(mn)-y(mx))+'" fill="'+z[2]+'"/>'});
      [0,1,2].forEach(function(v){h+='<line x1="26" x2="'+(W-8)+'" y1="'+y(v)+'" y2="'+y(v)+'" stroke="'+(v?'#e6e6e6':'#000')+'"/><text x="18" y="'+(y(v)+4)+'" text-anchor="end">'+v+'</text>'});
      for(var k=0;k<11;k++){var d=k*365+1;if(d>a&&d<=b)h+='<line x1="'+x(d)+'" x2="'+x(d)+'" y1="'+(H-20)+'" y2="'+(H-15)+'" stroke="#888"/>'+((b-a)/365<(W<500?6:12)||k%2===0?'<text x="'+(x(d)+3)+'" y="'+(H-5)+'">'+(b-a<2600&&W>500?anio(d):k+1)+'</text>':'')}
      vis.forEach(function(e,i){var p=pos[i],u=-9;for(var q=e[0];q<Math.min(e[0]+26,N);q++)if(Y0[q]!==null)u=Math.max(u,Y0[q]);h+='<line x1="'+p[2]+'" x2="'+p[2]+'" y1="'+(ver?16+p[0]*15:y(mx))+'" y2="'+(y(u)-4)+'" stroke="#777" stroke-dasharray="1 3"/>'+(ver?'':'')});
      h+='<path d="'+camino(x,y,a,b,b-a>2500?3:1)+'" fill="none" stroke="#ffa500" stroke-width="2.4" stroke-linejoin="round"/>';
      if(ver)vis.forEach(function(e,i){var p=pos[i];h+='<text x="'+p[1]+'" y="'+(12+p[0]*15)+'" text-anchor="middle" style="paint-order:stroke;stroke:#fff;stroke-width:3px">'+e[1]+'</text>'});
      g.innerHTML=h;
      var X=function(d){return 6+(W-12)*d/N},z='<path d="'+camino(X,function(v){return 44-15*v},0,N,6)+'" fill="none" stroke="#ffa500" stroke-width="1.3"/>';t.setAttribute('viewBox','0 0 '+W+' 58');t.style.height='58px';
      z+='<rect x="6" width="'+(X(a)-6)+'" height="58" fill="#777" opacity=".4"/><rect x="'+X(b)+'" width="'+(W-6-X(b))+'" height="58" fill="#777" opacity=".4"/><rect x="'+X(a)+'" width="'+(X(b)-X(a))+'" y="1" height="56" fill="transparent" stroke="#12519b"/>';
      [a,b].forEach(function(d){z+='<rect x="'+(X(d)-5)+'" width="10" y="15" height="28" rx="3" fill="#12519b"/>'});t.innerHTML=z;t.setAttribute('aria-valuenow',a);t.setAttribute('aria-valuemin',0);t.setAttribute('aria-valuemax',N);t.setAttribute('aria-valuetext',anio(a+1)+(es?' a ':' to ')+anio(b));
      var M=-9,d0=0;for(k=a;k<b;k++)if(Y0[k]!==null&&Y0[k]>M){M=Y0[k];d0=k+1}
      res.textContent=(es?'Del ':'From ')+anio(a+1)+(es?' al ':' to ')+anio(b)+(es?', ':', ')+(b-a)+(es?' días. Máximo del tramo: ':' days. Highest value: ')+n(M)+(es?', el día ':', on day ')+d0+'. '+vis.length+(es?' hechos. Datos simulados.':' events. Simulated data.')}
    function va(p,q){a=Math.max(0,Math.round(p));b=Math.min(N,Math.round(q));dib()}
    function D(ev){var r=t.getBoundingClientRect();return (ev.clientX-r.left-6)*N/(r.width-12)}
    t.addEventListener('pointerdown',function(ev){var d=D(ev),e=18*N/W;m=Math.abs(d-a)<e?['a']:Math.abs(d-b)<e?['b']:d>a&&d<b?['m',d,a,b]:null;if(!m){var w=(b-a)/2;va(Math.min(Math.max(d-w,0),N-2*w),Math.max(Math.min(d+w,N),2*w));m=['m',d,a,b]}try{t.setPointerCapture(ev.pointerId)}catch(e){}ev.preventDefault()});
    t.addEventListener('pointermove',function(ev){if(!m)return;var d=D(ev);if(m[0]==='a')va(Math.min(d,b-120),b);else if(m[0]==='b')va(a,Math.max(d,a+120));else{var k=Math.min(Math.max(d-m[1],-m[2]),N-m[3]);va(m[2]+k,m[3]+k)}});
    ['pointerup','pointercancel'].forEach(function(z){t.addEventListener(z,function(){m=null})});
    t.addEventListener('keydown',function(ev){var k={ArrowRight:90,ArrowLeft:-90}[ev.key];if(!k)return;ev.preventDefault();k=Math.min(Math.max(k,-a),N-b);va(a+k,b+k)});
    (es?[['Los once años',0,N],['La crisis',2640,3650],['Los años tranquilos',0,2555]]:[['All eleven years',0,N],['The crisis',2640,3650],['The quiet years',0,2555]]).forEach(function(z){var x=document.createElement('button');x.type='button';x.textContent=z[0];x.addEventListener('click',function(){va(z[1],z[2])});c.querySelector('.barra').appendChild(x)});
    window.addEventListener('resize',function(){if(c.isConnected&&c.clientWidth-28!==W)dib()});dib()
  }).catch(function(){c.textContent=''})}
function todo(){serie();tablero();mapa();curva();embudo();red();anios();interactivas();pestanas();idioma();abanico();argumento();ojo();forma()}
document.addEventListener('DOMContentLoaded',todo);
if(window.gitbook)gitbook.events.bind('page.change',todo);
})();
