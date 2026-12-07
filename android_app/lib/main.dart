import 'package:flutter/material.dart';
import 'api.dart';

void main() => runApp(const MeuAssistenteApp());

class MeuAssistenteApp extends StatelessWidget {
  const MeuAssistenteApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Meu Assistente',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D5B45)), useMaterial3: true),
    home: const GatePage(),
  );
}

class GatePage extends StatefulWidget {
  const GatePage({super.key});
  @override State<GatePage> createState()=>_GatePageState();
}
class _GatePageState extends State<GatePage> {
  bool loading=true;
  @override void initState(){super.initState(); _check();}
  Future<void> _check() async {
    try { final t=await Api.token(); if(t!=null) { await Api.request('/me'); if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomePage())); } }
    catch (_) { await Api.clearToken(); }
    if(mounted) setState(()=>loading=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(body:Center(child:loading?const CircularProgressIndicator():const AuthPage()));
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override State<AuthPage> createState()=>_AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final email=TextEditingController(), password=TextEditingController(), name=TextEditingController();
  bool register=false, busy=false;
  String error='';
  Future<void> submit() async {
    setState(()=>{busy=true,error=''});
    try {
      if(register) await Api.request('/register',method:'POST',auth:false,data:{'name':name.text.trim(),'email':email.text.trim(),'password':password.text});
      final result=await Api.request('/login',method:'POST',auth:false,data:{'email':email.text.trim(),'password':password.text});
      await Api.saveToken(result['token'] as String);
      if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomePage()));
    } catch(e) { setState(()=>error=e.toString().replaceFirst('Exception: ','')); }
    if(mounted) setState(()=>busy=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:420),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Icon(Icons.auto_awesome,size:56,color:Color(0xFF0D5B45)), const SizedBox(height:12),
    const Text('Meu Assistente',textAlign:TextAlign.center,style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),
    const Text('Finanças pessoais + Mafeecar',textAlign:TextAlign.center),
    const SizedBox(height:28),
    if(register) TextField(controller:name,decoration:const InputDecoration(labelText:'Nome',border:OutlineInputBorder())),
    if(register) const SizedBox(height:12),
    TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'E-mail',border:OutlineInputBorder())),
    const SizedBox(height:12),
    TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Senha (mínimo 8 caracteres)',border:OutlineInputBorder())),
    if(error.isNotEmpty) Padding(padding:const EdgeInsets.only(top:12),child:Text(error,style:const TextStyle(color:Colors.red))),
    const SizedBox(height:16),
    FilledButton(onPressed:busy?null:submit,child:Text(busy?'Aguarde...':register?'Criar conta':'Entrar')),
    TextButton(onPressed:()=>setState(()=>{register=!register,error=''}),child:Text(register?'Já tenho conta — entrar':'Criar nova conta'))
  ]))))));
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  Map<String,dynamic> data={}; bool loading=true; String error='';
  @override void initState(){super.initState(); refresh();}
  Future<void> refresh() async {
    try { final r=await Api.request('/dashboard'); setState(()=>{data=r,error='',loading=false}); }
    catch(e){setState(()=>{error=e.toString(),loading=false});}
  }
  String money(dynamic v)=>'R\$ ${(double.tryParse('$v')??0).toStringAsFixed(2).replaceAll('.',',')}';
  Future<void> logout() async { await Api.request('/logout',method:'POST'); await Api.clearToken(); if(mounted) Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const AuthPage()),(_)=>false); }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Meu Assistente'),actions:[IconButton(onPressed:refresh,icon:const Icon(Icons.refresh)),IconButton(onPressed:logout,icon:const Icon(Icons.logout))]),
    body:loading?const Center(child:CircularProgressIndicator()):RefreshIndicator(onRefresh:refresh,child:ListView(padding:const EdgeInsets.all(16),children:[
      Text('Olá, ${data['user']?['name']??''}!',style:Theme.of(context).textTheme.headlineSmall),
      const Text('Resumo do mês'), const SizedBox(height:12),
      if(error.isNotEmpty) Text(error,style:const TextStyle(color:Colors.red)),
      Wrap(spacing:10,runSpacing:10,children:[
        MetricCard(title:'Entradas',value:money(data['entradas_mes']),icon:Icons.south_west),
        MetricCard(title:'Saídas',value:money(data['saidas_mes']),icon:Icons.north_east),
        MetricCard(title:'Saldo',value:money(data['saldo_mes']),icon:Icons.account_balance_wallet),
        MetricCard(title:'OS abertas',value:'${data['ordens_abertas']??0}',icon:Icons.car_repair),
      ]),
      const SizedBox(height:24),
      Text('Acesso rápido',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),
      ListTile(leading:const Icon(Icons.add_card),title:const Text('Novo lançamento financeiro'),subtitle:const Text('Entrada ou saída pessoal/oficina'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const TransactionPage())).then((_)=>refresh())),
      ListTile(leading:const Icon(Icons.people_alt),title:const Text('Clientes da oficina'),subtitle:const Text('Cadastrar e consultar clientes'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CustomersPage()))),
      ListTile(leading:const Icon(Icons.assignment),title:const Text('Ordens de serviço'),subtitle:const Text('Cadastrar ordem de serviço'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const WorkOrdersPage()))),
      ListTile(leading:const Icon(Icons.chat),title:const Text('WhatsApp Business'),subtitle:const Text('Integração é configurada no servidor'),onTap:()=>showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('WhatsApp oficial'),content:const Text('Configure as credenciais da Cloud API no servidor. O token nunca deve ficar no aplicativo.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Entendi'))]))),
      const SizedBox(height:12),const Text('Versão inicial — configure a API HTTPS antes de usar.',style:TextStyle(color:Colors.grey))
    ])),
  );
}

class MetricCard extends StatelessWidget {
  final String title,value; final IconData icon;
  const MetricCard({super.key,required this.title,required this.value,required this.icon});
  @override Widget build(BuildContext context)=>SizedBox(width:MediaQuery.of(context).size.width>600?260:(MediaQuery.of(context).size.width-42)/2,child:Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const SizedBox(height:8),Text(title),Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold))]))));
}

class TransactionPage extends StatefulWidget { const TransactionPage({super.key}); @override State<TransactionPage> createState()=>_TransactionPageState(); }
class _TransactionPageState extends State<TransactionPage> {
  final desc=TextEditingController(), amount=TextEditingController(), category=TextEditingController(text:'Geral');
  String scope='pessoal',kind='saida',error=''; bool busy=false;
  Future<void> save() async {
    setState(()=>{busy=true,error=''});
    try { await Api.request('/transactions',method:'POST',data:{'scope':scope,'kind':kind,'description':desc.text.trim(),'category':category.text.trim().isEmpty?'Geral':category.text.trim(),'amount':double.tryParse(amount.text.replaceAll(',','.'))??0,'transaction_date':DateTime.now().toIso8601String().substring(0,10)}); if(mounted) Navigator.pop(context); }
    catch(e){setState(()=>error=e.toString().replaceFirst('Exception: ',''));}
    if(mounted)setState(()=>busy=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Novo lançamento')),body:ListView(padding:const EdgeInsets.all(16),children:[
    DropdownButtonFormField(value:scope,decoration:const InputDecoration(labelText:'Conta',border:OutlineInputBorder()),items:const [DropdownMenuItem(value:'pessoal',child:Text('Pessoal')),DropdownMenuItem(value:'oficina',child:Text('Mafeecar — oficina'))],onChanged:(v)=>setState(()=>scope=v??'pessoal')),
    const SizedBox(height:12),DropdownButtonFormField(value:kind,decoration:const InputDecoration(labelText:'Tipo',border:OutlineInputBorder()),items:const [DropdownMenuItem(value:'entrada',child:Text('Entrada')),DropdownMenuItem(value:'saida',child:Text('Saída'))],onChanged:(v)=>setState(()=>kind=v??'saida')),
    const SizedBox(height:12),TextField(controller:desc,decoration:const InputDecoration(labelText:'Descrição',border:OutlineInputBorder())),
    const SizedBox(height:12),TextField(controller:category,decoration:const InputDecoration(labelText:'Categoria',border:OutlineInputBorder())),
    const SizedBox(height:12),TextField(controller:amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Valor (R\$)',border:OutlineInputBorder())),
    if(error.isNotEmpty) Text(error,style:const TextStyle(color:Colors.red)),const SizedBox(height:16),FilledButton(onPressed:busy?null:save,child:Text(busy?'Salvando...':'Salvar lançamento'))
  ]));
}

class CustomersPage extends StatefulWidget { const CustomersPage({super.key}); @override State<CustomersPage> createState()=>_CustomersPageState(); }
class _CustomersPageState extends State<CustomersPage> {
  List items=[]; bool loading=true; String error='';
  @override void initState(){super.initState();load();}
  Future<void> load() async {try{items=(await Api.request('/customers'))['items'] as List;setState(()=>loading=false);}catch(e){setState(()=>{error=e.toString(),loading=false});}}
  Future<void> add() async {
    final n=TextEditingController(),p=TextEditingController(),v=TextEditingController(),plate=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Novo cliente'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'Nome')),TextField(controller:p,decoration:const InputDecoration(labelText:'Telefone')),TextField(controller:v,decoration:const InputDecoration(labelText:'Veículo')),TextField(controller:plate,decoration:const InputDecoration(labelText:'Placa'))])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Salvar'))]));
    if(ok==true){try{await Api.request('/customers',method:'POST',data:{'name':n.text,'phone':p.text,'vehicle':v.text,'plate':plate.text});await load();}catch(e){setState(()=>error=e.toString());}}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Clientes')),floatingActionButton:FloatingActionButton(onPressed:add,child:const Icon(Icons.add)),body:loading?const Center(child:CircularProgressIndicator()):ListView(children:[if(error.isNotEmpty) ListTile(title:Text(error,style:const TextStyle(color:Colors.red))),...items.map((x)=>ListTile(leading:const Icon(Icons.person),title:Text('${x['name']}'),subtitle:Text('${x['phone']??''} • ${x['vehicle']??''} ${x['plate']??''}')))]));
}

class WorkOrdersPage extends StatefulWidget { const WorkOrdersPage({super.key}); @override State<WorkOrdersPage> createState()=>_WorkOrdersPageState(); }
class _WorkOrdersPageState extends State<WorkOrdersPage> {
  List items=[]; bool loading=true; String error='';
  @override void initState(){super.initState();load();}
  Future<void> load() async {try{items=(await Api.request('/work-orders'))['items'] as List;setState(()=>loading=false);}catch(e){setState(()=>{error=e.toString(),loading=false});}}
  Future<void> add() async {
    final v=TextEditingController(),plate=TextEditingController(),desc=TextEditingController(),amount=TextEditingController(text:'0');
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Nova ordem de serviço'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:v,decoration:const InputDecoration(labelText:'Veículo')),TextField(controller:plate,decoration:const InputDecoration(labelText:'Placa')),TextField(controller:desc,decoration:const InputDecoration(labelText:'Serviço / defeito'),maxLines:3),TextField(controller:amount,decoration:const InputDecoration(labelText:'Valor R\$'),keyboardType:TextInputType.number)])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Salvar'))]));
    if(ok==true){try{await Api.request('/work-orders',method:'POST',data:{'vehicle':v.text,'plate':plate.text,'description':desc.text,'amount':double.tryParse(amount.text.replaceAll(',','.'))??0});await load();}catch(e){setState(()=>error=e.toString());}}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Ordens de serviço')),floatingActionButton:FloatingActionButton(onPressed:add,child:const Icon(Icons.add)),body:loading?const Center(child:CircularProgressIndicator()):ListView(children:[if(error.isNotEmpty) ListTile(title:Text(error,style:const TextStyle(color:Colors.red))),...items.map((x)=>ListTile(leading:const Icon(Icons.car_repair),title:Text('${x['vehicle']} — ${x['plate']??''}'),subtitle:Text('${x['description']} • R\$ ${x['amount']} • ${x['status']}')))]));
}
