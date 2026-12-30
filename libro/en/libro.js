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
  var c=L[0];c.innerHTML='<label for="red-sel">'+(es?'Elige una administradora o toca un fondo':'Choose a manager or tap a fund')+'</label><select id="red-sel"></select><canvas role="img" aria-label="'+(es?'Red de fondos simulada':'Simulated fund network')+'"></canvas><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap14':'ch14')+'-red.js').then(function(){
    var N=RED.n,E=RED.e,S=c.querySelector('select'),cv=c.querySelector('canvas'),x=cv.getContext('2d'),res=c.querySelector('.res'),foco=-1,W,k,ox,oy;
    var T=es?['fondo mutuo','fondo de inversión','fondo privado']:['mutual fund','investment fund','private fund'];
    var A={};N.forEach(function(n){if(n[1])A[n[1]]=1});
    [''].concat(Object.keys(A).sort()).forEach(function(a){var o=document.createElement('option');o.value=a;o.textContent=a||(es?'Todas':'All');S.appendChild(o)});
    var xs=N.map(function(n){return n[3]}),ys=N.map(function(n){return n[4]}),mx=Math.min.apply(0,xs),Mx=Math.max.apply(0,xs),my=Math.min.apply(0,ys),My=Math.max.apply(0,ys);
    function px(n){return ox+(n[3]-mx)*k}function py(n){return oy+(n[4]-my)*k}
    function medir(){W=cv.clientWidth;var r=window.devicePixelRatio||1,H=W*1.02;cv.width=W*r;cv.height=H*r;cv.style.height=H+'px';x.setTransform(r,0,0,r,0,0);k=Math.min((W-24)/(Mx-mx),(H-24)/(My-my));ox=(W-k*(Mx-mx))/2;oy=(H-k*(My-my))/2}
    function dib(){x.clearRect(0,0,W,W*1.02);var a=S.value,on={};
      if(foco>=0){on[foco]=1;E.forEach(function(e){if(e[0]===foco)on[e[1]]=1;if(e[1]===foco)on[e[0]]=1})}
      else if(a)N.forEach(function(n,i){if(n[1]===a)on[i]=1});
      var todo=foco<0&&!a;
      E.forEach(function(e){var p=N[e[0]],q=N[e[1]],v=foco>=0?(e[0]===foco||e[1]===foco):(a?(on[e[0]]||on[e[1]]):true);
        x.globalAlpha=todo?.3:(v?.75:.05);x.strokeStyle=foco>=0?(e[0]===foco?'#d43d51':'#257de0'):p[6];x.lineWidth=v&&!todo?1:.5;x.beginPath();x.moveTo(px(p),py(p));
        var mxx=(px(p)+px(q))/2+(py(q)-py(p))*.08,myy=(py(p)+py(q))/2-(px(q)-px(p))*.08;x.quadraticCurveTo(mxx,myy,px(q),py(q));x.stroke();
        if(v){var g=Math.atan2(py(q)-myy,px(q)-mxx),t=todo?2.5:5;x.fillStyle=x.strokeStyle;x.beginPath();x.moveTo(px(q),py(q));x.lineTo(px(q)-t*Math.cos(g-.4),py(q)-t*Math.sin(g-.4));x.lineTo(px(q)-t*Math.cos(g+.4),py(q)-t*Math.sin(g+.4));x.fill()}});
      N.forEach(function(n,i){var r=(1.6+Math.sqrt(n[5])*1.2)*Math.max(.8,W/700),X=px(n),Y=py(n);x.globalAlpha=todo||on[i]?1:.13;x.fillStyle=n[6];x.beginPath();
        if(n[2]===0)x.arc(X,Y,r,0,7);else if(n[2]===1)x.rect(X-r,Y-r,2*r,2*r);else{x.moveTo(X,Y-r*1.5);x.lineTo(X+r*1.5,Y);x.lineTo(X,Y+r*1.5);x.lineTo(X-r*1.5,Y)}x.fill();
        if(i===foco){x.lineWidth=2;x.strokeStyle='#191919';x.stroke()}});x.globalAlpha=1;
      if(foco>=0){var n=N[foco],s=E.filter(function(e){return e[0]===foco}),q=E.filter(function(e){return e[1]===foco}).length;s.sort(function(a,b){return b[2]-a[2]});
        var l=s.slice(0,5).map(function(e){return N[e[1]][0]+' ('+(es?String(e[2]).replace('.',','):e[2])+'%)'}).join(', ');
        res.textContent=n[0]+', '+T[n[2]]+'. '+(es?'Recibe de '+q+(q===1?' fondo':' fondos')+' (azul). Invierte en '+s.length+' (rojo)'+(l?': '+l:'')+(s.length>5?' y otros.':'.'):'Receives from '+q+(q===1?' fund':' funds')+' (blue). Invests in '+s.length+' (red)'+(l?': '+l:'')+(s.length>5?' and others.':'.'))}
      else if(a){var m=N.filter(function(n){return n[1]===a}).length,d=E.filter(function(e){return N[e[0]][1]===a}),z=d.filter(function(e){return N[e[1]][1]===a}).length;
        res.textContent=es?a+': '+m+' fondos. De sus '+d.length+' inversiones en otros fondos, '+z+' quedan en la misma administradora.':a+': '+m+' funds. Of its '+d.length+' holdings in other funds, '+z+' stay with the same manager.'}
      else res.textContent=es?'659 fondos y 1.500 inversiones. Red simulada.':'659 funds and 1,500 holdings. Simulated network.'}
    function cerca(e){var b=cv.getBoundingClientRect(),X=e.clientX-b.left,Y=e.clientY-b.top,m=196,i0=-1;N.forEach(function(n,i){var d=Math.pow(px(n)-X,2)+Math.pow(py(n)-Y,2);if(d<m){m=d;i0=i}});return i0}
    cv.addEventListener('click',function(e){foco=cerca(e);if(foco>=0)S.value='';dib()});
    cv.addEventListener('mousemove',function(e){cv.style.cursor=cerca(e)>=0?'pointer':'default'});
    S.addEventListener('change',function(){foco=-1;dib()});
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
  var c=L[0];c.innerHTML='<label for="curva-mes">'+(es?'Mes ':'Month ')+'<output>209</output></label><input id="curva-mes" type="range" min="1" max="240" value="209"> <button type="button">'+(es?'Ver la película':'Play the film')+'</button><canvas role="img" aria-label="'+(es?'Curva de tasas de cada mes':'Yield curve of each month')+'"></canvas><p class="res" aria-live="polite"></p>';
  cargar('img/'+(es?'cap16':'ch16')+'-curva.js').then(function(){
    var P=[1,3,6,12,24,36,48,60,120],I=c.querySelector('input'),B=c.querySelector('button'),O=c.querySelector('output'),cv=c.querySelector('canvas'),x=cv.getContext('2d'),res=c.querySelector('.res'),W,H,t=0;
    function n(v,d){v=v.toFixed(d);return (es?v.replace('.',','):v).replace('-','−')}
    function X(p){return 34+(W-46)*p/120}function Y(v){return 10+(H-40)*(10-v)/10}
    function ns(b,p){var z=.0609*p,s=(1-Math.exp(-z))/z;return b[0]+b[1]*s+b[2]*(s-Math.exp(-z))}
    function lin(b){x.beginPath();for(var p=1;p<=120;p++)p>1?x.lineTo(X(p),Y(ns(b,p))):x.moveTo(X(p),Y(ns(b,p)));x.stroke()}
    function medir(){W=cv.clientWidth;H=Math.max(260,W*.52);var r=window.devicePixelRatio||1;cv.width=W*r;cv.height=H*r;cv.style.height=H+'px';x.setTransform(r,0,0,r,0,0)}
    function dib(){var m=+I.value,y=CURVA.y[m-1],b=CURVA.b[m-1],d=y[8]-y[0];O.textContent=m;x.globalAlpha=1;x.fillStyle='#0b0d11';x.fillRect(0,0,W,H);x.font='12px Inter,sans-serif';x.textBaseline='middle';x.lineWidth=1;
      [0,2,4,6,8,10].forEach(function(v){x.strokeStyle='#22262e';x.beginPath();x.moveTo(34,Y(v));x.lineTo(W-6,Y(v));x.stroke();x.fillStyle='#b8b8b8';x.textAlign='right';x.fillText(v,26,Y(v))});
      x.textAlign='center';[1,24,60,120].forEach(function(p){x.fillText(p,Math.min(X(p),W-12),H-19)});x.fillText(es?'plazo en meses':'maturity in months',X(60),H-6);
      x.strokeStyle='#ffb000';x.lineWidth=1.2;for(var k=Math.max(1,m-12);k<m;k++){x.globalAlpha=.06+.3*(k-m+12)/12;lin(CURVA.b[k-1])}
      x.globalAlpha=1;x.lineWidth=2.8;x.strokeStyle=x.fillStyle=d<0?'#f2f2f2':'#ffb000';lin(b);P.forEach(function(p,i){x.beginPath();x.arc(X(p),Y(y[i]),4,0,7);x.fill()});
      res.textContent=(es?'A 1 mes: '+n(y[0],2)+'%. A 10 años: '+n(y[8],2)+'%. '+(d<0?'La curva está al revés':'La curva sube')+', '+n(Math.abs(d),2)+' puntos. Nivel '+n(b[0],1)+', pendiente '+n(b[1],1)+', curvatura '+n(b[2],1)+'. Datos simulados.':
        '1 month: '+n(y[0],2)+'%. 10 years: '+n(y[8],2)+'%. '+(d<0?'The curve is inverted':'The curve slopes up')+', '+n(Math.abs(d),2)+' points. Level '+n(b[0],1)+', slope '+n(b[1],1)+', curvature '+n(b[2],1)+'. Simulated data.')}
    function parar(){clearInterval(t);t=0;B.textContent=es?'Ver la película':'Play the film';res.setAttribute('aria-live','polite')}
    B.addEventListener('click',function(){if(t)return parar();if(+I.value>=240)I.value=1;B.textContent=es?'Pausa':'Pause';res.setAttribute('aria-live','off');t=setInterval(function(){if(!cv.isConnected)return clearInterval(t);I.value=+I.value+1;dib();if(+I.value>=240)parar()},90)});
    I.addEventListener('input',function(){if(t)parar();dib()});
    window.addEventListener('resize',function(){if(cv.isConnected&&cv.clientWidth!==W){medir();dib()}});medir();dib()
  }).catch(function(){c.textContent=''})}
function todo(){curva();embudo();red();anios();interactivas();pestanas();idioma();abanico();argumento();ojo();forma()}
document.addEventListener('DOMContentLoaded',todo);
if(window.gitbook)gitbook.events.bind('page.change',todo);
})();
