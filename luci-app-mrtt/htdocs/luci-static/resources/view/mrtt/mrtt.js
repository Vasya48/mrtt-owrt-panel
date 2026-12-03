'use strict';
'require view';
'require form';
'require ui';
'require uci';
'require fs';
'require rpc';
var callServiceList = rpc.declare({ object:'service', method:'list', params:['name'], expect:{} });
function decodeMrttLink(link) {
	var s = link.trim();
	if (s.toLowerCase().indexOf('mrtt://') === 0) s = s.substring(7);
	var bin = atob(s.replace(/-/g,'+').replace(/_/g,'/'));
	var raw = Uint8Array.from(bin, function(c){ return c.charCodeAt(0); });
	return crypto.subtle.digest('SHA-256', new TextEncoder().encode('mrtt-chiper-key'))
		.then(function(kh){ return crypto.subtle.importKey('raw', kh, {name:'AES-GCM'}, false, ['decrypt']); })
		.then(function(key){ return crypto.subtle.decrypt({name:'AES-GCM', iv: raw.slice(0,12)}, key, raw.slice(12)); })
		.then(function(pt){
			var q = new URLSearchParams(new TextDecoder().decode(pt).replace('connect?',''));
			var h = (q.get('hashes')||'').split('+').filter(Boolean);
			return { server:q.get('host')||'', port:q.get('peer')||'46000', password:q.get('password')||'',
				vk:h.join(','), jitsi:q.get('jitsi')||'', transport:q.get('jitsi')?'jitsi':'vk' };
		});
}
function addrFrom(out){ var i=(out||'').indexOf('inet '); return i<0?'':out.substring(i+5).split(' ')[0]; }
return view.extend({
	load: function() {
		return Promise.all([ uci.load('mrtt'),
			L.resolveDefault(callServiceList('mrtt'), {}),
			L.resolveDefault(fs.exec('/sbin/ip', ['-4','addr','show','mrtt0']), {code:1}) ]);
	},
	render: function(data) {
		var svc = data[1]||{};
		var run = !!(svc.mrtt && svc.mrtt.instances && Object.keys(svc.mrtt.instances).length);
		var addr = (data[2] && data[2].code===0) ? addrFrom(data[2].stdout) : '';
		var m = new form.Map('mrtt', _('MRTT'));
		var s = m.section(form.NamedSection,'global','mrtt',_('Connection')); s.anonymous=true; s.addremove=false;
		var o;
		o=s.option(form.Flag,'enabled',_('Enable')); o.rmempty=false;
		o=s.option(form.Value,'server',_('Server (VPS IP)')); o.datatype='host'; o.rmempty=false;
		o=s.option(form.Value,'port',_('Port')); o.datatype='port'; o.placeholder='46000';
		o=s.option(form.Value,'password',_('Password')); o.password=true; o.rmempty=false;
		o=s.option(form.ListValue,'transport',_('Transport')); o.value('vk','VK'); o.value('jitsi','Jitsi'); o.default='vk';
		o=s.option(form.Value,'vk',_('VK hash')); o.depends('transport','vk');
		o=s.option(form.Value,'jitsi',_('Jitsi room')); o.depends('transport','jitsi');
		s=m.section(form.NamedSection,'global','mrtt',_('Core')); s.anonymous=true;
		o=s.option(form.Value,'workers',_('Workers')); o.datatype='uinteger'; o.placeholder='20';
		o=s.option(form.ListValue,'obfs',_('Obfs')); o.value('unified','unified'); o.value('video','video'); o.value('turn','turn'); o.value('none','none');
		o=s.option(form.ListValue,'turn_transport',_('TURN')); o.value('udp','udp'); o.value('tcp','tcp');
		o=s.option(form.ListValue,'srtp_mode',_('SRTP')); o.value('auto','auto'); o.value('dtls','dtls');
		o=s.option(form.ListValue,'fingerprint',_('Fingerprint')); o.value('chrome','chrome'); o.value('firefox','firefox'); o.value('safari','safari');
		s=m.section(form.NamedSection,'global','mrtt',_('Routing')); s.anonymous=true;
		o=s.option(form.Value,'lan_if',_('LAN iface')); o.placeholder='br-lan';
		o=s.option(form.Value,'tun_name',_('TUN')); o.placeholder='mrtt0';
		o=s.option(form.Value,'table',_('Table')); o.datatype='uinteger';
		o=s.option(form.Value,'mtu',_('MTU')); o.datatype='uinteger'; o.placeholder='1280';
		var imp = E('div',{'class':'cbi-section'},[
			E('h3',_('Import mrtt://')),
			E('textarea',{id:'mrtt-link',rows:3,style:'width:100%',placeholder:'mrtt://...'}),
			E('div',{'class':'cbi-page-actions'},[
				E('button',{'class':'btn cbi-button-action','click':ui.createHandlerFn(this,function(){
					return decodeMrttLink(document.getElementById('mrtt-link').value).then(function(d){
						uci.set('mrtt','global','server',d.server); uci.set('mrtt','global','port',d.port);
						uci.set('mrtt','global','password',d.password); uci.set('mrtt','global','transport',d.transport);
						if(d.vk) uci.set('mrtt','global','vk',d.vk); if(d.jitsi) uci.set('mrtt','global','jitsi',d.jitsi);
						return uci.save();
					}).then(function(){return uci.apply();}).then(function(){ location.reload(); })
					.catch(function(e){ ui.addNotification(null,E('p',_('Link error: ')+e),'danger'); });
				})},_('Import'))])]);
		var act = E('div',{'class':'cbi-page-actions'},[
			E('button',{'class':'btn cbi-button-apply','click':ui.createHandlerFn(this,function(){
				return fs.exec('/etc/init.d/mrtt',['restart']).then(function(){ location.reload(); }); })},_('Start')), ' ',
			E('button',{'class':'btn cbi-button-remove','click':ui.createHandlerFn(this,function(){
				return fs.exec('/etc/init.d/mrtt',['stop']).then(function(){ location.reload(); }); })},_('Stop'))]);
		var st = E('div',{'class':'cbi-section'},[ E('h3',_('Status')),
			E('p',[ E('strong',{style:'color:'+(run?'green':'red')}, run?_('running'):_('stopped')),
				' - mrtt0: ', E('code', addr||_('no address')) ])]);
		return Promise.all([ m.render(), st, imp, act ]).then(function(n){ return E('div',{},n); });
	},
	handleSaveApply:null, handleSave:null, handleReset:null
});
