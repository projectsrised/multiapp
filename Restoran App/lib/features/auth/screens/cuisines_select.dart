


import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../restaurant/domain/models/cuisine_model.dart';

class CuisinesSelect extends StatefulWidget {
  const CuisinesSelect({super.key});

  @override
  State<CuisinesSelect> createState() => _CuisinesSelectState();
}

class _CuisinesSelectState extends State<CuisinesSelect> {

ScrollController slc = ScrollController();
var data =Get.arguments;

  TextEditingController ctx= TextEditingController(); 
List<Cuisines> filtered = [];
List<String> selected = [];
List<String> selectedname = [];
String search = "";
@override
  void initState() {
    // TODO: implement initState
    super.initState();


if(data!=null){

filtered = data["list_all"];
selected= data["selected"];
selectedname= data["selectedname"];

}



    
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    slc.dispose();
    ctx.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
appBar: AppBar(
  backgroundColor: Colors.grey.shade100,
  automaticallyImplyLeading: false,
  actions: [TextButton(onPressed: (){


Get.back(result: {"name":selectedname,"id":selected});

  }, child: Text("Tamam",style: TextStyle(color: Colors.blue),))],
  title: TextFormField(

onChanged: (value) {
  

  setState(() {
    search=value;

List<Cuisines> b = data["list_all"];

    filtered = b.where((a)=>a.name!.toLowerCase().contains(search.toLowerCase())).toList();
  });
},
  controller: ctx,
  decoration: InputDecoration(
   
    hintText: "ara...",
    prefixIcon: Icon(Icons.search, color: Colors.grey.shade700),
    filled: true,
    fillColor: Colors.transparent, // Açık gri arka plan
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none, // Kenarlığı kaldırır
    ),
    contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  ),
)
,surfaceTintColor: Colors.white,),


body: Column(
  children: [




 selectedname.isEmpty?SizedBox(): Container(
height: 60,
width: double.infinity,
  decoration: BoxDecoration(




  ),

  child: RawScrollbar(
    controller: slc,
  thumbVisibility: true,
  trackVisibility: true,
  thickness: 3, // Kaydırma çubuğunun kalınlığı
  radius: Radius.circular(2), // Köşeleri yuvarlak yap
    child: ListView.builder(
      controller: slc,
    itemCount: selectedname.length,
    scrollDirection: Axis.horizontal,
      itemBuilder: (context, index) {
        return Container(
    
    
    
    
    
    
          alignment: Alignment.center,
        margin: EdgeInsets.only(left: 10,right: 5,top: 10,bottom: 10),
    
    
          child:  Chip(
            
            shape: StadiumBorder()
            ,
            backgroundColor: Colors.red, deleteIcon: Icon(Icons.cancel,color: Colors.white,),onDeleted: () {
            
    setState(() {
                selectedname.remove(selectedname[index]);
                           selected.remove(selected[index]);
    });
    
          },label:Text("${selectedname[index]}",style: TextStyle(color: Colors.white),) )
        );
      }
    ),
  ),
),


    Expanded(
      child: GridView.builder(
        padding: EdgeInsets.all(12),
        
        itemCount: filtered.length,
        gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 1,crossAxisSpacing: 10,mainAxisExtent: 60,mainAxisSpacing: 10), itemBuilder:(context, index) {
        
      
      return InkWell(
 onTap: () {
            setState(() {

              if(selectedname.contains(filtered[index].name!)){
            selectedname.remove(filtered[index].name!);
             selected.remove(filtered[index].id!.toString());
              }else{
      selectedname.add(filtered[index].name!);
               selected.add(filtered[index].id!.toString());
              }
  
            });
          },
        child: Container(
        alignment: Alignment.center,
          decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade400)
          ),
          child: ListTile(
        
           
            visualDensity: VisualDensity.compact,
            contentPadding: EdgeInsets.only(left: 10,right: 10),
          trailing: Icon(selectedname.contains(filtered[index].name)?Icons.check_box:  Icons.check_box_outline_blank),
            title: Text(filtered[index].name!),
          ),
        ),
      );
      
      },),
    ),
  ],
),

    );
  }

  List<String> mutfakTurleri = [
  "Hamburger",
  "Sokak Lezzetleri",
  "Fast Food",
  "Kebap",
  "Izgara",
  "Deniz Ürünleri",
  "Pizza",
  "Tatlılar",
  "Kahvaltı",
  "Dünya Mutfağı",
  "Meksika Mutfağı",
  "Asya Mutfağı",
  "Japon Mutfağı",
  "İtalyan Mutfağı",
  "Türk Mutfağı",
  "Vejetaryen",
  "Vegan",
  "Sağlıklı Beslenme",
  "Barbekü",
  "Hint Mutfağı",
  "Uzak Doğu Mutfağı",
  "Tavuk Yemekleri",
  "Çorba Çeşitleri",
  "Döner",
  "Ev Yemekleri",
  "Akdeniz Mutfağı",
  "Latin Amerika Mutfağı",
  "Balkan Mutfağı",
  "Fransız Mutfağı",
  "Ortadoğu Mutfağı"
];

}


