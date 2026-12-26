//importing libraries
import java.io.File;//allows to read the flight data from the file 
import java.util.ArrayList;//allows you to store the data without having to store flight objects in arrays of defined size basically
import java.util.HashMap;//stores with "key" and "value" organisation for flight data like flight departure is the key and then the actual time is value
import java.io.FileNotFoundException;//exception if the file isnt found "to try and catch essentially"
import java.util.Scanner;//Scanner to read in text from the user
import java.util.Set;
import java.util.HashSet;
import java.util.Arrays;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Calendar;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

class Flight{//defines flight class with attributes given by subbu
//declaring attributes of the class flight (public cus available everywhere in this essentially)
  public int id;//unique flight identification
  public int flightDate;//the flight date is as an integer which gets formatted into dd/mm/yyy
  public int flightNumberMarketingAirline;//the airline code for that airline (e.g. EK for emirates or AA for american airlines) same as IATA just for booking the plane
  public int originWac;//origin world area code
  public int destWac;//destination world area code
  public int crsDepTime;//scheduled departure time
  public int depTime;//actualy departure time
  public int crsArrTime;//scheduled departure time
  public int arrTime;//scheduled arrival time
  public int distance;//flight distance in miles
  public int depLate;//delay timings of the departure of the flight
  public int arrLate;//delay timings of the arrival of the flight
  public boolean cancelled;//if flights been cancelled attribute
  public boolean diverted;//flights been diverted attribute
  public String iataCodeMarketingAirline;//Iata coding is the way the airline code for that airline (e.g. EK for emirates or AA for american airlines)
  public String origin;//the origin place of that flight
  public String originCityName; //the origin city name of that flight
  public String originState;//the origin state of the flight
  public String dest;//the actual destination of the flight
  public String destCityName;//destination citys name of that flight
  public String destState;//destination state of that flight
 
 
 //dynamicallly store the values with key and value mechanism 
  public HashMap<String,Integer>propertiesInt=new HashMap<String,Integer>();
  public HashMap<String,Boolean>propertiesBool=new HashMap<String,Boolean>();
  public HashMap<String,String>propertiesStr=new HashMap<String,String>();

//this is a constructor which initialises the flight object from above with details
  public Flight(
    int id,
    int flightDate,
    String iataCodeMarketingAirline,
    int flightNumberMarketingAirline,
    String origin,
    String originCityName,
    String originState,
    int originWac,
    String dest,
    String destCityName,
    String destState,
    int destWac,
    int crsDepTime,
    int depTime,
    int crsArrTime,
    int arrTime,
    boolean cancelled,
    boolean diverted,
    int distance
    //sherwin
  ){//these "this statements" assign values to the instance variables that come from the csv "Each (this.) variable gets the corresponding input value."
    this.id=id;
    this.flightDate=flightDate;
    this.flightNumberMarketingAirline=flightNumberMarketingAirline;
    this.originWac=originWac;
    this.destWac=destWac;
    this.crsDepTime=crsDepTime;
    this.depTime=depTime;
    this.crsArrTime=crsArrTime;
    this.arrTime=arrTime;
    this.distance=distance;
    // if(arrTime==-1){
    //   this.arrLate=-1;
    // }else{
    //   this.arrLate=crsArrTime-arrTime;
    //   if(arrLate<0){
    //     this.arrLate=0;
    //   }

    // }
    // this.depLate=crsDepTime-depTime;
    // if(depLate<0){
    //   this.depLate=0;
    // }
    
    //Maps each integer field (heading in table) to a string key for easier lookup.
    propertiesInt.put("id",this.id);
    propertiesInt.put("flightDate",this.flightDate);
    propertiesInt.put("flightNumberMarketingAirline",this.flightNumberMarketingAirline);
    propertiesInt.put("originWac",this.originWac);
    propertiesInt.put("destWac",this.destWac);
    propertiesInt.put("crsDepTime",this.crsDepTime);
    propertiesInt.put("depTime",this.depTime);
    propertiesInt.put("crsArrTime",this.crsArrTime);
    propertiesInt.put("arrTime",this.arrTime);
    propertiesInt.put("distance",this.distance);
    propertiesInt.put("arrLate",this.arrLate);
    propertiesInt.put("depLate",this.depLate);

//these add te boolean properties
    this.cancelled=cancelled;
    this.diverted=diverted;
    propertiesBool.put("cancelled",this.cancelled);
    propertiesBool.put("diverted",this.diverted);

// add string properties
    this.iataCodeMarketingAirline=iataCodeMarketingAirline;
    this.origin=origin;
    this.originCityName=originCityName;
    this.originState=originState;
    this.dest=dest;
    this.destCityName=destCityName;
    this.destState=destState;
    propertiesStr.put("iataCodeMarketingAirline",this.iataCodeMarketingAirline);
    propertiesStr.put("origin",this.origin);
    propertiesStr.put("originCityName",this.originCityName);
    propertiesStr.put("originState",this.originState);
    propertiesStr.put("dest",this.dest);
    propertiesStr.put("destCityName",this.destCityName);
    propertiesStr.put("destState",this.destState);
  }
//Ovveriding a toString method 
  @Override
  public String toString(){
    return
    "Flight Date: "+flightDate+"\n"+
    "IATA Code Marketing Airline: "+iataCodeMarketingAirline+"\n"+
    "Flight Number Marketing Airline: "+flightNumberMarketingAirline+"\n"+
    "Origin: "+origin+"\n"+
    "Origin City Name: "+originCityName+"\n"+
    "Origin State: "+originState+"\n"+
    "Origin Wac: "+originWac+"\n"+
    "Destination: "+dest+"\n"+
    "Dest City Name: "+destCityName+"\n"+
    "Dest State: "+destState+"\n"+
    "Dest Wac: "+destWac+"\n"+
    "CRS Departure Time: "+crsDepTime+"\n"+
    "Departure Time: "+(depTime==-1?"N/A":depTime)+"\n"+
    "CRS Arrival Time: "+crsArrTime+"\n"+
    "Arrival Time: "+(arrTime==-1?"N/A":arrLate)+"\n"+
    "Cancelled: "+cancelled+"\n"+
    "Diverted: "+diverted+"\n"+
    "Distance: "+distance+"\n"
    // +
    // "Arrival Lateness: "+arrLate+"\n"+
    // "Departure Lateness: "+depLate+"\n"
    ;
  }
}
//Formats flight data into a readable string output.
//Handles missing values (e.g., depTime == -1 means "N/A").

class PP2025{//this class is responsible for managing the actual flight data and organising it into different categories
  private HashMap<String,int[]>toOrderInt=new HashMap<String,int[]>();
  private HashMap<String,int[]>toOrderBool=new HashMap<String,int[]>();
  private HashMap<String,int[]>toOrderStr=new HashMap<String,int[]>();//stores sorting order for different properties


  private ArrayList<Flight> flightsList=new ArrayList<Flight>();//flightslist holds it dynamically before the sorting gets done and then the flights is the array thats gona be finalised after sorting
  // each list contain index of class Flight
  // they are ordered in such that index 0 is lowest and index length-1 is highest yea
  // lowest can be lowest in  value or alphabetically
  public Flight[]flights;
  public int[]flightDateOrder;
  public int[]iataCodeMarketingAirlineOrder;
  public int[]flightNumberMarketingAirlineOrder;
  public int[]originOrder;
  public int[]originCityNameOrder;
  public int[]originStateOrder;
  public int[]originWacOrder;
  public int[]destOrder;
  public int[]destCityNameOrder;
  public int[]destStateOrder;
  public int[]destWacOrder;
  public int[]crsDepTimeOrder;
  public int[]depTimeOrder;
  public int[]crsArrTimeOrder;
  public int[]arrTimeOrder;
  public int[]cancelledOrder;
  public int[]divertedOrder;
  public int[]distanceOrder;//initialisation wi arrays 
  // public int[]arrLateOrder;
  // public int[]depLateOrder;

//ACTUALLY READING THE DATA FROM THE FILE  BY PARSING EACH ROW AND EXTRACTING THE FIELDS ACCORDINLY
  public void loadFlights(String path){
    try{//handleing exceptions
    
      final int NUMBER_BASE=10;
      boolean[]intToBool={false,true};//defines constant for decimal number system 
      File flight=new File(path);//array which maps 0 adn 1 to false and true
      Scanner flightReader = new Scanner(flight);//creates file object representing the file at the given path

      // skips heading titles
      flightReader.nextLine();//opens file to read
      System.out.println("STARTED!");//starts to read

      // for(int i=0;i<32;i++){ // replace ↓ with this to read n lines
      while(flightReader.hasNext()){ // replace ↑ with this to read full file
        Scanner reader=new Scanner(flightReader.nextLine());//looping through remaining row in each line of file
        reader.useDelimiter(",");//commass to split the values in csv

        // get MM/dd/yyyy format
        Scanner flightDateReader=new Scanner(reader.next());
        flightDateReader.useDelimiter(" ");
        String flightDateReaderResult=flightDateReader.next();
        flightDateReader.close();
        // convert to yyyyMMdd format
        flightDateReader=new Scanner(flightDateReaderResult);
        flightDateReader.useDelimiter("/");
        // First part is month (MM)
        String month = flightDateReader.next();
        // Second part is day (DD)
        String day = flightDateReader.next();
        // Third part is year (YYYY)
        String year = flightDateReader.next();
        // Build date in yyyyMMdd format for internal storage
        flightDateReaderResult = year + month + day;
        int flightDate=Integer.parseInt(flightDateReaderResult,NUMBER_BASE);
        flightDateReader.close();
//reads first value from line like iata or down and stores accordingly 
        String iataCodeMarketingAirline=reader.next();

        int flightNumberMarketingAirline=Integer.parseInt(reader.next(),NUMBER_BASE);
//here origin ariport and stores in according place
        String origin=reader.next();

        reader.useDelimiter("\"");
        // remove unread "," at the beginning
        reader.next();
        String originCityName=reader.next();
        reader.useDelimiter(",");
        // remove unread "\"" at the beginning
        reader.next();

        String originState=reader.next();

        int originWac=Integer.parseInt(reader.next(),NUMBER_BASE);

        String dest=reader.next();

        reader.useDelimiter("\"");
        // remove unread "," at the beginning
        reader.next();
        String destCityName=reader.next();
        reader.useDelimiter(",");
        // remove unread "\"" at the beginning
        reader.next();

        String destState=reader.next();

        int destWac=Integer.parseInt(reader.next(),NUMBER_BASE);
        
        int crsDepTime=Integer.parseInt(reader.next(),NUMBER_BASE);
        
        // assign to -1 if no departure time given
        String depTimeResult=reader.next();
        if(depTimeResult.length()==0){
          depTimeResult="-1";
        }
        int depTime=Integer.parseInt(depTimeResult,NUMBER_BASE);
        
        int crsArrTime=Integer.parseInt(reader.next(),NUMBER_BASE);
        
        // assign to -1 if no arrival time given
        String arrTimeResult=reader.next();
        if(arrTimeResult.length()==0){
          arrTimeResult="-1";
        }
        int arrTime=Integer.parseInt(arrTimeResult,NUMBER_BASE);
        
        boolean cancelled=intToBool[(int)Double.parseDouble(reader.next())];

        boolean diverted=intToBool[(int)Double.parseDouble(reader.next())];

        int distance=(int)Double.parseDouble(reader.next());

        flightsList.add(new Flight(
          flightsList.size(),
          flightDate,
          iataCodeMarketingAirline,
          flightNumberMarketingAirline,
          origin,
          originCityName,
          originState,
          originWac,
          dest,
          destCityName,
          destState,
          destWac,
          crsDepTime,
          depTime,
          crsArrTime,
          arrTime,
          cancelled,
          diverted,
          distance
        ));
        reader.close();
      }
      

      System.out.println("FLIGHT LOADED!");

      // initalize array
      int flightsListSize=flightsList.size();
      flights=new Flight[flightsListSize];
      // int
      flightDateOrder=new int[flightsListSize];
      flightNumberMarketingAirlineOrder=new int[flightsListSize];
      originWacOrder=new int[flightsListSize];
      destWacOrder=new int[flightsListSize];
      crsDepTimeOrder=new int[flightsListSize];
      depTimeOrder=new int[flightsListSize];
      crsArrTimeOrder=new int[flightsListSize];
      arrTimeOrder=new int[flightsListSize];
      distanceOrder=new int[flightsListSize];
      // bool
      cancelledOrder=new int[flightsListSize];
      divertedOrder=new int[flightsListSize];
      // string
      iataCodeMarketingAirlineOrder=new int[flightsListSize];
      originOrder=new int[flightsListSize];
      originCityNameOrder=new int[flightsListSize];
      originStateOrder=new int[flightsListSize];
      destOrder=new int[flightsListSize];
      destCityNameOrder=new int[flightsListSize];
      destStateOrder=new int[flightsListSize];
      // arrLateOrder=new int[flightsListSize];
      // depLateOrder=new int[flightsListSize];


      // specify array to sort
      // int
      // HashMap<String,int[]>toOrderInt=new HashMap<String,int[]>();

      toOrderInt.put("flightDate",flightDateOrder);
      toOrderInt.put("flightNumberMarketingAirline",flightNumberMarketingAirlineOrder);
      toOrderInt.put("originWac",originWacOrder);
      toOrderInt.put("destWac",destWacOrder);
      toOrderInt.put("crsDepTime",crsDepTimeOrder);
      toOrderInt.put("depTime",depTimeOrder);
      toOrderInt.put("crsArrTime",crsArrTimeOrder);
      toOrderInt.put("arrTime",arrTimeOrder);
      toOrderInt.put("distance",distanceOrder);
      // toOrderInt.put("arrLate",arrLateOrder);
      // toOrderInt.put("depLate",depLateOrder);
      // bool
      toOrderBool.put("cancelled",cancelledOrder);
      toOrderBool.put("diverted",divertedOrder);
      // string
      toOrderStr.put("iataCodeMarketingAirline",iataCodeMarketingAirlineOrder);
      toOrderStr.put("origin",originOrder);
      toOrderStr.put("originCityName",originCityNameOrder);
      toOrderStr.put("originState",originStateOrder);
      toOrderStr.put("dest",destOrder);
      toOrderStr.put("destCityName",destCityNameOrder);
      toOrderStr.put("destState",destStateOrder);

      // initialize sorting
      // int
      HashMap<String,ArrayList<Integer>>carrierInt=new HashMap<String,ArrayList<Integer>>();
      HashMap<String,ArrayList<Integer>>orderListInt=new HashMap<String,ArrayList<Integer>>();
      for(String i:toOrderInt.keySet()){
        carrierInt.put(i,new ArrayList<Integer>());
        orderListInt.put(i,new ArrayList<Integer>());
      }
      // bool
      HashMap<String,int[]>boolHead=new HashMap<String,int[]>();
      final int BOOL_HEAD_START=0;
      final int BOOL_HEAD_END=1;
      for(String i:toOrderBool.keySet()){
        int[]boolHeadIndex={0,flightsListSize-1};
        boolHead.put(i,boolHeadIndex);
      }
      // string
      HashMap<String,ArrayList<String>>carrierStr=new HashMap<String,ArrayList<String>>();
      HashMap<String,ArrayList<Integer>>orderListStr=new HashMap<String,ArrayList<Integer>>();
      for(String i:toOrderStr.keySet()){
        carrierStr.put(i,new ArrayList<String>());
        orderListStr.put(i,new ArrayList<Integer>());
      }
      System.out.println("ARRAY INITIALIZED!");
      // sort
      for(int i=0,length=flightsListSize;i<length;i++){
        flights[i]=flightsList.get(i);
        final Flight ELEMENT=flights[i];

        // int
        for(String j:toOrderInt.keySet()){
            ArrayList<Integer>carrier=carrierInt.get(j);
            int value=ELEMENT.propertiesInt.get(j);
            int tempInt=binarySearch(carrier,value);
            carrier.add(tempInt,value);
            orderListInt.get(j).add(tempInt,ELEMENT.propertiesInt.get("id"));
        }

        // bool
        for(String j:toOrderBool.keySet()){
          int[]head=boolHead.get(j);
          if(ELEMENT.propertiesBool.get(j)){
            toOrderBool.get(j)[boolHead.get(j)[BOOL_HEAD_START]]=i;
            head[BOOL_HEAD_START]++;
          }else{
            toOrderBool.get(j)[boolHead.get(j)[BOOL_HEAD_END]]=i;
            head[BOOL_HEAD_END]--;
          }
        }


        // string
        for(String j:toOrderStr.keySet()){
          ArrayList<String>carrier=carrierStr.get(j);
          String value=ELEMENT.propertiesStr.get(j);

          int tempInt=binarySearch(carrier,value);
          carrier.add(tempInt,value);
          orderListStr.get(j).add(tempInt,ELEMENT.propertiesInt.get("id"));
        }
        
      };
      System.out.println("ARRAY SORTED!");
      // convert list to array
      for(int i=0,length=flightsListSize;i<length;i++){
        // int
        for(String j:toOrderInt.keySet()){
          toOrderInt.get(j)[i]=orderListInt.get(j).get(i);
        }
        // string
        for(String j:toOrderStr.keySet()){
          toOrderStr.get(j)[i]=orderListStr.get(j).get(i);
        }
      };

      // for peeking only. don't waste comp speed :)
      // int
      // System.out.println("flightDateOrder");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //   System.out.println(flights[flightDateOrder[i]].flightDate+","+flightDateOrder[i]);
      // }
      // System.out.println("flightNumberMarketingAirline");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[flightNumberMarketingAirlineOrder[i]].flightNumberMarketingAirline+","+flightNumberMarketingAirlineOrder[i]);
      // }
      // System.out.println("originWac");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[originWacOrder[i]].originWac+","+originWacOrder[i]);
      // }
      // System.out.println("destWac");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[destWacOrder[i]].destWac+","+destWacOrder[i]);
      // }
      // System.out.println("crsDepTime");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[crsDepTimeOrder[i]].crsDepTime+","+crsDepTimeOrder[i]);
      // }
      // System.out.println("depTime");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[depTimeOrder[i]].depTime+","+depTimeOrder[i]);
      // }
      // System.out.println("crsArrTime");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[crsArrTimeOrder[i]].crsArrTime+","+crsArrTimeOrder[i]);
      // }
      // System.out.println("arrTime");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[arrTimeOrder[i]].arrTime+","+arrTimeOrder[i]);
      // }
      // System.out.println("distance");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[distanceOrder[i]].distance+","+distanceOrder[i]);
      // }
      // System.out.println("arrLate");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[arrLateOrder[i]].arrLate+","+arrLateOrder[i]);
      // }
      // System.out.println("depLate");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[depLateOrder[i]].depLate+","+depLateOrder[i]);
      // }

      // bool
      // System.out.println("cancelled");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[cancelledOrder[i]].cancelled+","+cancelledOrder[i]);
      // }
      // System.out.println("diverted");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[divertedOrder[i]].diverted+","+divertedOrder[i]);
      // }

      // string
      // System.out.println("iataCodeMarketingAirline");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[iataCodeMarketingAirlineOrder[i]].iataCodeMarketingAirline+","+iataCodeMarketingAirlineOrder[i]);
      // };
      // System.out.println("origin");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[originOrder[i]].origin+","+originOrder[i]);
      // };
      // System.out.println("originCityName");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[originCityNameOrder[i]].originCityName+","+originCityNameOrder[i]);
      // };
      // System.out.println("originState");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[originStateOrder[i]].originState+","+originStateOrder[i]);
      // };
      // System.out.println("dest");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[destOrder[i]].dest+","+destOrder[i]);
      // };
      // System.out.println("destCityName");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[destCityNameOrder[i]].destCityName+","+destCityNameOrder[i]);
      // };
      // System.out.println("destState");
      // for(int i=0,length=flightsListSize;i<length;i++){
      //     System.out.println(flights[destStateOrder[i]].destState+","+destStateOrder[i]);
      // };
      System.out.println("ARRAY LOADED!");//Alex till the part lalith and gian did

      flightReader.close();
        
    } catch (FileNotFoundException e){
      e.printStackTrace();
    }
  }
  public int binarySearch(ArrayList<Integer>array,int key){

    int high=array.size();
    if(high==0)return 0;
    int low=0;
    int mid;
    while(true){
        mid=low+(high-low)/2;
        if(key<array.get(mid)){
            if(high==mid)return high;
            high=mid;
        }else{
            if(low==mid)return high;
            low=mid;
        }
    }
  }
  
  public int binarySearch(ArrayList<String>array,String key){
    int high=array.size();
    if(high==0)return 0;
    int low=0;
    int mid;
    while(true){
        mid=low+(high-low)/2;
        if(this.isLessThan(key,array.get(mid))){
            if(high==mid)return high;
            high=mid;
        }else{
            if(low==mid)return high;
            low=mid;
        }
    }
  }

  public int binarySearch(int[]array,String id,boolean key){
    System.out.println(id);
    System.out.println(1);
    if(key==true)return 0;
    int high=array.length;
    if(high==0)return 0;
    int low=0;
    int mid;
    while(true){ 
        mid=low+(high-low)/2;
        if(!flights[array[mid]].propertiesBool.get(id)){
            if(high==mid)return high;
            high=mid;
        }else{
            if(low==mid)return high;
            low=mid;
        }
    }
  }

  public int binarySearch(int[]array,String id,int key){
    int high=array.length;
    if(high==0)return 0;
    int low=0;
    int mid;
    while(true){
        mid=low+(high-low)/2;
        if(key<flights[array[mid]].propertiesInt.get(id)){
            if(high==mid)return high;
            high=mid;
        }else{
            if(low==mid)return high;
            low=mid;
        }
    }
  }

  public int binarySearch(int[]array,String id,String key){
    int high=array.length;
    if(high==0)return 0;
    int low=0;
    int mid;
    while(true){
        mid=low+(high-low)/2;
        if(isLessThan(key,flights[array[mid]].propertiesStr.get(id))){
            if(high==mid)return high;
            high=mid;
        }else{
            if(low==mid)return high;
            low=mid;
        }
    }
  }

  private boolean isLessThan(String value0,String value1){
    int length=Math.max(value0.length(),value1.length());
    while(value0.length()<length) {
      value0+=" ";
    }
    while(value1.length()<length) {
      value1+=" ";
    }
    for(int i=0;i<length;i++){
      if(value0.charAt(i)<value1.charAt(i)){
        return true;
      }else if(value0.charAt(i)>value1.charAt(i)){
        return false;
      }
    }
    return false;
  }

  public HashMap<String,int[]>getToOrderInt(){
    return toOrderInt;
  }
  public HashMap<String,int[]>getToOrderStr(){
    return toOrderStr;
  }
  public HashMap<String,int[]>getToOrderBool(){
    return toOrderBool;
  }

  // Combined method for getting graph data for both visualization types
  public Object getGraphData(String filterType, String dateRange, String thirdParam, String chartType) {
    return getGraphData(filterType, dateRange, thirdParam, chartType, "N/A", "N/A", "");
  }
  
  // Extended method with new filters
  public Object getGraphData(String filterType, String dateRange, String thirdParam, String chartType, 
                            String direction, String magnitude, String wacFilter) {
    if (chartType.equals("distance-based")) {
      // Distance-based visualization (airports on x-axis)
      ArrayList<Float> distances = new ArrayList<Float>();
      ArrayList<String> labels = new ArrayList<String>();
      HashMap<String, Integer> airportFlightCounts = new HashMap<String, Integer>();
      
      // First pass to count flights per airport for magnitude filtering
      if (!magnitude.equals("N/A")) {
        for (Flight flight : flights) {
          String label = "";
          if (thirdParam.equals("Origin")) {
            label = flight.origin + " (" + flight.originState + ")";
          } else {
            label = flight.dest + " (" + flight.destState + ")";
          }
          
          // Count flights per airport
          if (airportFlightCounts.containsKey(label)) {
            airportFlightCounts.put(label, airportFlightCounts.get(label) + 1);
          } else {
            airportFlightCounts.put(label, 1);
          }
        }
      }
      
      // Second pass to apply all filters
      for (Flight flight : flights) {
        // Check date range
        if (!dateRange.equals("N/A")) {
          String flightDateStr = formatFlightDate(flight.flightDate);
          String flightRange = getDateRange(flightDateStr);
          if (!flightRange.equals(dateRange)) continue;
        }
        
        // Check filter type for cancelled/diverted
        if (filterType.equals("Cancelled") && !flight.cancelled) continue;
        if (filterType.equals("Diverted") && !flight.diverted) continue;
        
        // Add the flight data point
        String label = "";
        if (thirdParam.equals("Origin")) {
          label = flight.origin + " (" + flight.originState + ")";
          
          // Apply WAC filter
          if (wacFilter.length() > 0 && !String.valueOf(flight.originWac).equals(wacFilter)) {
            continue;
          }
        } else {
          label = flight.dest + " (" + flight.destState + ")";
          
          // Apply WAC filter
          if (wacFilter.length() > 0 && !String.valueOf(flight.destWac).equals(wacFilter)) {
            continue;
          }
        }
        
        // Apply direction filter
        if (!direction.equals("N/A")) {
          String airportCode = thirdParam.equals("Origin") ? flight.origin : flight.dest;
          boolean matchesDirection = false;
          
          // Get coordinates from airport code
          // This assumes you have a global airportCoordinates HashMap
          if (airportCoordinates.containsKey(airportCode)) {
            float[] coords = airportCoordinates.get(airportCode);
            float x = coords[0]; // Normalized between 0 and 1, where 0 = West, 1 = East
            float y = coords[1]; // Normalized between 0 and 1, where 0 = North, 1 = South
            
            if (direction.equals("East") && x >= 0.6) matchesDirection = true;
            else if (direction.equals("West") && x <= 0.4) matchesDirection = true;
            else if (direction.equals("North") && y <= 0.5) matchesDirection = true;
            else if (direction.equals("South") && y >= 0.5) matchesDirection = true;
          }
          
          if (!matchesDirection) continue;
        }
        
        // Apply magnitude filter
        if (!magnitude.equals("N/A") && airportFlightCounts.containsKey(label)) {
          int flightCount = airportFlightCounts.get(label);
          
          if (magnitude.equals("High") && flightCount < 50) continue;
          else if (magnitude.equals("Medium") && (flightCount < 20 || flightCount >= 50)) continue;
          else if (magnitude.equals("Low") && flightCount >= 20) continue;
        }
        
        // Only add if we haven't seen this airport yet
        if (!labels.contains(label)) {
          labels.add(label);
          distances.add((float)flight.distance);
        }
      }
      
      // Convert to array format
      float[][] result = new float[2][distances.size()];
      for (int i = 0; i < distances.size(); i++) {
        result[0][i] = i; // x position (index)
        result[1][i] = distances.get(i); // y position (distance)
      }
      
      return result;
    } else {
      // Distribution visualization (distance ranges on x-axis)
      int[] data = new int[6]; // 6 categories for visualization
      
      for (Flight flight : flights) {
        // Check date range
        if (!dateRange.equals("N/A")) {
          String flightDateStr = formatFlightDate(flight.flightDate);
          String flightRange = getDateRange(flightDateStr);
          if (!flightRange.equals(dateRange)) continue;
        }
        
        // Check distance range
        if (!thirdParam.equals("N/A")) {
          boolean inRange = false;
          if (thirdParam.endsWith("+")) {
            int minDist = Integer.parseInt(thirdParam.split("km")[0].trim());
            inRange = flight.distance >= minDist;
          } else {
            String[] parts = thirdParam.split(" - ");
            int minDist = Integer.parseInt(parts[0].replace("km", "").trim());
            int maxDist = Integer.parseInt(parts[1].replace("km", "").trim());
            inRange = flight.distance >= minDist && flight.distance < maxDist;
          }
          if (!inRange) continue;
        }
        
        // Check filter type
        if (filterType.equals("Cancelled") && !flight.cancelled) continue;
        if (filterType.equals("Diverted") && !flight.diverted) continue;
        
        // Apply WAC filter
        if (wacFilter.length() > 0) {
          // Determine which WAC to use based on the view type context
          // For simplicity, use originWac for now
          if (!String.valueOf(flight.originWac).equals(wacFilter) && 
              !String.valueOf(flight.destWac).equals(wacFilter)) {
            continue;
          }
        }
        
        // Apply direction filter
        if (!direction.equals("N/A")) {
          // For simplicity, check both origin and dest
          boolean matchesDirection = false;
          
          if (airportCoordinates.containsKey(flight.origin)) {
            float[] coords = airportCoordinates.get(flight.origin);
            float x = coords[0];
            float y = coords[1];
            
            if (direction.equals("East") && x >= 0.6) matchesDirection = true;
            else if (direction.equals("West") && x <= 0.4) matchesDirection = true;
            else if (direction.equals("North") && y <= 0.5) matchesDirection = true;
            else if (direction.equals("South") && y >= 0.5) matchesDirection = true;
          }
          
          if (airportCoordinates.containsKey(flight.dest)) {
            float[] coords = airportCoordinates.get(flight.dest);
            float x = coords[0];
            float y = coords[1];
            
            if (direction.equals("East") && x >= 0.6) matchesDirection = true;
            else if (direction.equals("West") && x <= 0.4) matchesDirection = true;
            else if (direction.equals("North") && y <= 0.5) matchesDirection = true;
            else if (direction.equals("South") && y >= 0.5) matchesDirection = true;
          }
          
          if (!matchesDirection) continue;
        }
        
        // We can't easily apply magnitude filter for distribution visualization
        // as it would require counting all flights to all airports
        
        // Add to appropriate bucket
        incrementBucket(data, flight.distance);
      }
      
      return data;
    }
  }
  
  // Helper method to increment the appropriate distance bucket
  private void incrementBucket(int[] data, int distance) {
    if (distance < 1000) data[0]++;
    else if (distance < 2000) data[1]++;
    else if (distance < 3000) data[2]++;
    else if (distance < 4000) data[3]++;
    else if (distance < 5000) data[4]++;
    else data[5]++;
  }

  // Get airport list for filtering
  public String[] getAirportFilterOptions() {
    return new String[]{"Origin", "Destination"};
  }
  
  // Get labels for the x-axis based on current filter
  public String[] getGraphLabels(String airportFilter) {
    Set<String> uniqueAirports = new HashSet<String>();
    
    for (Flight flight : flights) {
      if (airportFilter.equals("Origin")) {
        uniqueAirports.add(flight.origin + " (" + flight.originState + ")");
      } else {
        uniqueAirports.add(flight.dest + " (" + flight.destState + ")");
      }
    }
    
    String[] labels = uniqueAirports.toArray(new String[0]);
    Arrays.sort(labels);
    return labels;
  }
  
  // Get max distance for y-axis scaling
  public float getMaxDistance() {
    float max = 0;
    for (Flight flight : flights) {
      if (flight.distance > max) {
        max = flight.distance;
      }
    }
    return max;
  }

  // Method to get data for bar/line charts based on criteria
  public int[] getDistributionData(String filterType, String dateRange, String distanceRange) {
    return getDistributionData(filterType, dateRange, distanceRange, "N/A", "N/A", "N/A", "");
  }
  
  // Extended method with new filter parameters
  public int[] getDistributionData(String filterType, String dateRange, String distanceRange, 
                                  String viewType, String direction, String magnitude, String wacFilter) {
    int[] data = new int[6]; // 6 categories for visualization
    
    for (Flight flight : flights) {
      // Check date range
      if (!dateRange.equals("N/A")) {
        String flightDateStr = formatFlightDate(flight.flightDate);
        String flightRange = getDateRange(flightDateStr);
        if (!flightRange.equals(dateRange)) continue;
      }
      
      // Check distance range
      if (!distanceRange.equals("N/A")) {
        boolean inRange = false;
        if (distanceRange.endsWith("+")) {
          int minDist = Integer.parseInt(distanceRange.split("km")[0].trim());
          inRange = flight.distance >= minDist;
        } else {
          String[] parts = distanceRange.split(" - ");
          int minDist = Integer.parseInt(parts[0].replace("km", "").trim());
          int maxDist = Integer.parseInt(parts[1].replace("km", "").trim());
          inRange = flight.distance >= minDist && flight.distance < maxDist;
        }
        if (!inRange) continue;
      }
      
      // Check filter type
      if (filterType.equals("Cancelled") && !flight.cancelled) continue;
      if (filterType.equals("Diverted") && !flight.diverted) continue;
      
      // Apply view type filter (Arrivals/Departures)
      if (!viewType.equals("N/A")) {
        // Skip if not relevant to the view type
        // No specific implementation needed here as this is handled in the visualization
      }
      
      // Apply WAC filter
      if (wacFilter.length() > 0) {
        // Check both origin and destination WAC
        if (!String.valueOf(flight.originWac).equals(wacFilter) && 
            !String.valueOf(flight.destWac).equals(wacFilter)) {
          continue;
        }
      }
      
      // Apply direction filter
      if (!direction.equals("N/A")) {
        boolean matchesDirection = false;
        
        // Check origin airport
        if (airportCoordinates.containsKey(flight.origin)) {
          float[] coords = airportCoordinates.get(flight.origin);
          float x = coords[0]; // Normalized between 0 and 1
          float y = coords[1]; // Normalized between 0 and 1
          
          if (direction.equals("East") && x >= 0.6) matchesDirection = true;
          else if (direction.equals("West") && x <= 0.4) matchesDirection = true;
          else if (direction.equals("North") && y <= 0.5) matchesDirection = true;
          else if (direction.equals("South") && y >= 0.5) matchesDirection = true;
        }
        
        // Check destination airport
        if (airportCoordinates.containsKey(flight.dest)) {
          float[] coords = airportCoordinates.get(flight.dest);
          float x = coords[0];
          float y = coords[1];
          
          if (direction.equals("East") && x >= 0.6) matchesDirection = true;
          else if (direction.equals("West") && x <= 0.4) matchesDirection = true;
          else if (direction.equals("North") && y <= 0.5) matchesDirection = true;
          else if (direction.equals("South") && y >= 0.5) matchesDirection = true;
        }
        
        if (!matchesDirection) continue;
      }
      
      // Apply magnitude filter - not easily applicable to distribution data
      // since it's based on per-airport counts, not individual flights
      
      // Add to appropriate bucket
      incrementBucket(data, flight.distance);
    }
    
    return data;
  }
  
  // Helper method to format flight date
  private String formatFlightDate(int dateInt) {
    String dateStr = String.valueOf(dateInt);
    // Convert from yyyyMMdd to MM/dd/yyyy format
    return dateStr.substring(4, 6) + "/" + // Month (MM)
           dateStr.substring(6) + "/" +    // Day (DD)
           dateStr.substring(0, 4);        // Year (YYYY)
  }
  
  // Helper method to get date range - now returns the exact date (no grouping)
  private String getDateRange(String date) {
    try {
      // Use MM/dd/yyyy format since that's how dates are stored in the CSV
      SimpleDateFormat sdf = new SimpleDateFormat("MM/dd/yyyy");
      Date dateObj = sdf.parse(date);
      
      // Just return the formatted date itself - no grouping
      return sdf.format(dateObj);
    } catch (Exception e) {
      return "N/A";
    }
  }
  
  // Get unique date ranges from the data
  public String[] getUniqueDateRanges() {
    Set<String> uniqueDates = new HashSet<String>();
    uniqueDates.add("N/A");
    
    List<String> datesList = new ArrayList<String>();
    
    for (Flight flight : flights) {
      // Convert flight date to MM/dd/yyyy format
      String date = formatFlightDate(flight.flightDate);
      if (!datesList.contains(date) && !date.equals("N/A")) {
        datesList.add(date);
      }
    }
    
    // Sort the dates chronologically
    Collections.sort(datesList, new Comparator<String>() {
      SimpleDateFormat format = new SimpleDateFormat("MM/dd/yyyy");
      
      public int compare(String date1, String date2) {
        try {
          return format.parse(date1).compareTo(format.parse(date2));
        } catch (Exception e) {
          return 0;
        }
      }
    });
    
    // Add all sorted dates to the set
    uniqueDates.addAll(datesList);
    
    // Convert to array
    String[] dateRanges = uniqueDates.toArray(new String[0]);
    
    return dateRanges;
  }
  
  // Get unique distance ranges from the data
  public String[] getUniqueDistanceRanges() {
    Set<String> uniqueRanges = new HashSet<String>();
    uniqueRanges.add("N/A");
    
    // Define distance ranges
    int[] ranges = {0, 1000, 2000, 3000, 4000, 5000};
    
    for (Flight flight : flights) {
      for (int i = 0; i < ranges.length - 1; i++) {
        if (flight.distance >= ranges[i] && flight.distance < ranges[i+1]) {
          uniqueRanges.add(ranges[i] + "km - " + ranges[i+1] + "km");
          break;
        }
      }
      if (flight.distance >= ranges[ranges.length-1]) {
        uniqueRanges.add(ranges[ranges.length-1] + "km +");
      }
    }
    
    // Convert to array and sort
    String[] distanceRanges = uniqueRanges.toArray(new String[0]);
    Arrays.sort(distanceRanges, (a, b) -> {
      if (a.equals("N/A")) return -1;
      if (b.equals("N/A")) return 1;
      return extractMinDistance(a) - extractMinDistance(b);
    });
    
    return distanceRanges;
  }
  
  // Helper method to extract minimum distance from range string
  private int extractMinDistance(String range) {
    if (range.equals("N/A")) return -1;
    return Integer.parseInt(range.split("km")[0].trim());
  }

  // Method to get airport and distance data for visualization
  public ArrayList<AirportDistanceData> getAirportData(String filterType, String dateRange, String distanceRange, String viewType) {
    ArrayList<AirportDistanceData> result = new ArrayList<AirportDistanceData>();
    HashMap<String, Integer> airportDistances = new HashMap<String, Integer>();
    
    for (Flight flight : flights) {
      // Check date range
      if (!dateRange.equals("N/A")) {
        String flightDateStr = formatFlightDate(flight.flightDate);
        String flightRange = getDateRange(flightDateStr);
        if (!flightRange.equals(dateRange)) continue;
      }
      
      // Check distance range
      if (!distanceRange.equals("N/A")) {
        boolean inRange = false;
        if (distanceRange.endsWith("+")) {
          int minDist = Integer.parseInt(distanceRange.split("km")[0].trim());
          inRange = flight.distance >= minDist;
        } else {
          String[] parts = distanceRange.split(" - ");
          int minDist = Integer.parseInt(parts[0].replace("km", "").trim());
          int maxDist = Integer.parseInt(parts[1].replace("km", "").trim());
          inRange = flight.distance >= minDist && flight.distance < maxDist;
        }
        if (!inRange) continue;
      }
      
      // Check filter type
      if (filterType.equals("Cancelled") && !flight.cancelled) continue;
      if (filterType.equals("Diverted") && !flight.diverted) continue;
      
      // Get appropriate airport based on view type
      String airport, state;
      
      // Handle N/A view type - include both arrivals and departures
      if (viewType.equals("N/A")) {
        // For N/A, we'll include both origin and destination airports
        // First add the origin airport
        airport = flight.origin;
        state = flight.originState;
        String originKey = airport + " (" + state + ")";
        
        if (!airportDistances.containsKey(originKey)) {
          airportDistances.put(originKey, flight.distance);
        } else {
          int currentTotal = airportDistances.get(originKey);
          airportDistances.put(originKey, (currentTotal + flight.distance) / 2);
        }
        
        // Then add the destination airport
        airport = flight.dest;
        state = flight.destState;
        String destKey = airport + " (" + state + ")";
        
        if (!airportDistances.containsKey(destKey)) {
          airportDistances.put(destKey, flight.distance);
        } else {
          int currentTotal = airportDistances.get(destKey);
          airportDistances.put(destKey, (currentTotal + flight.distance) / 2);
        }
        
        // Continue to next flight after adding both airports
        continue;
      }
      
      // If not N/A, use the specified view type
      airport = viewType.equals("Arrivals") ? flight.dest : flight.origin;
      state = viewType.equals("Arrivals") ? flight.destState : flight.originState;
      
      // Update airport distances
      String key = airport + " (" + state + ")";
      if (!airportDistances.containsKey(key)) {
        airportDistances.put(key, flight.distance);
      } else {
        // For multiple flights to/from same airport, use average distance
        int currentTotal = airportDistances.get(key);
        airportDistances.put(key, (currentTotal + flight.distance) / 2);
      }
    }
    
    // Convert map to list
    for (Map.Entry<String, Integer> entry : airportDistances.entrySet()) {
      result.add(new AirportDistanceData(entry.getKey(), entry.getValue()));
    }
    
    return result;
  }

  // Helper class for airport data
  public class AirportDistanceData {
    public String airport;
    public int distance;
    
    public AirportDistanceData(String airport, int distance) {
      this.airport = airport;
      this.distance = distance;
    }
  }//mohammed ahmed mohammed

  // Add these methods to support the map functionality
  public int getFlightDataCount() {
    return flights.length;
  }
  
  public FlightDataWrapper getFlightDataAt(int index) {
    if (index >= 0 && index < flights.length) {
      return new FlightDataWrapper(flights[index]);
    }
    return null;
  }

  // Add method to access flights array
  public Flight[] getFlights() {
    return flights;
  }
}

// Add a FlightData class that wraps the Flight class to provide necessary methods
class FlightDataWrapper {
  private Flight flight;
  
  public FlightDataWrapper(Flight flight) {
    this.flight = flight;
  }
  
  public String getOrigin() {
    return flight.origin;
  }
  
  public String getDest() {
    return flight.dest;
  }
  
  public int getFlightDate() {
    return flight.flightDate;
  }
  
  public int getDistance() {
    return flight.distance;
  }
  
  public boolean isDiverted() {
    return flight.diverted;
  }
  
  public boolean isCancelled() {
    return flight.cancelled;
  }
}//gian + lalith
