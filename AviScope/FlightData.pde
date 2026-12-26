import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.io.FileNotFoundException;
import java.util.Scanner;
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

// One flight, i.e. one row of the CSV file
class Flight{
  public int id;
  public int flightDate;
  public int flightNumberMarketingAirline;
  public int originWac;
  public int destWac;
  public int crsDepTime;
  public int depTime;
  public int crsArrTime;
  public int arrTime;
  public int distance;
  public int depLate;
  public int arrLate;
  public boolean cancelled;
  public boolean diverted;
  public String iataCodeMarketingAirline;
  public String origin;
  public String originCityName;
  public String originState;
  public String dest;
  public String destCityName;
  public String destState;

  public HashMap<String,Integer>propertiesInt=new HashMap<String,Integer>();
  public HashMap<String,Boolean>propertiesBool=new HashMap<String,Boolean>();
  public HashMap<String,String>propertiesStr=new HashMap<String,String>();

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
  ){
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

    // Also store each field by name, so code can look it up with a string like "distance"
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

    this.cancelled=cancelled;
    this.diverted=diverted;
    propertiesBool.put("cancelled",this.cancelled);
    propertiesBool.put("diverted",this.diverted);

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
  @Override
  // Turns a flight into readable text. A time of -1 means it was missing.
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
    ;
  }
}

// Loads every flight, keeps sorted indexes of them and answers the graphs' questions
class PP2025{
  // Each int[] holds flight positions in sorted order for one field,
  // so the flights themselves never have to be moved
  private HashMap<String,int[]>toOrderInt=new HashMap<String,int[]>();
  private HashMap<String,int[]>toOrderBool=new HashMap<String,int[]>();
  private HashMap<String,int[]>toOrderStr=new HashMap<String,int[]>();

  private ArrayList<Flight> flightsList=new ArrayList<Flight>();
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
  public int[]distanceOrder;

  // Reads the CSV line by line, creates a Flight for each row, then builds the sorted indexes
  public void loadFlights(String path){
    try{

      final int NUMBER_BASE=10;
      boolean[]intToBool={false,true};
      File flight=new File(path);
      Scanner flightReader = new Scanner(flight);

      // Skip the header row
      flightReader.nextLine();
      System.out.println("STARTED!");

      while(flightReader.hasNext()){
        Scanner reader=new Scanner(flightReader.nextLine());
        reader.useDelimiter(",");

        Scanner flightDateReader=new Scanner(reader.next());
        flightDateReader.useDelimiter(" ");
        String flightDateReaderResult=flightDateReader.next();
        flightDateReader.close();
        flightDateReader=new Scanner(flightDateReaderResult);
        flightDateReader.useDelimiter("/");
        String month = flightDateReader.next();
        String day = flightDateReader.next();
        String year = flightDateReader.next();
        flightDateReaderResult = year + month + day;
        int flightDate=Integer.parseInt(flightDateReaderResult,NUMBER_BASE);
        flightDateReader.close();
        String iataCodeMarketingAirline=reader.next();

        int flightNumberMarketingAirline=Integer.parseInt(reader.next(),NUMBER_BASE);
        String origin=reader.next();

        reader.useDelimiter("\"");
        reader.next();
        String originCityName=reader.next();
        reader.useDelimiter(",");
        reader.next();

        String originState=reader.next();

        int originWac=Integer.parseInt(reader.next(),NUMBER_BASE);

        String dest=reader.next();

        reader.useDelimiter("\"");
        reader.next();
        String destCityName=reader.next();
        reader.useDelimiter(",");
        reader.next();

        String destState=reader.next();

        int destWac=Integer.parseInt(reader.next(),NUMBER_BASE);

        int crsDepTime=Integer.parseInt(reader.next(),NUMBER_BASE);

        String depTimeResult=reader.next();
        if(depTimeResult.length()==0){
          depTimeResult="-1";
        }
        int depTime=Integer.parseInt(depTimeResult,NUMBER_BASE);

        int crsArrTime=Integer.parseInt(reader.next(),NUMBER_BASE);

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

      int flightsListSize=flightsList.size();
      flights=new Flight[flightsListSize];
      flightDateOrder=new int[flightsListSize];
      flightNumberMarketingAirlineOrder=new int[flightsListSize];
      originWacOrder=new int[flightsListSize];
      destWacOrder=new int[flightsListSize];
      crsDepTimeOrder=new int[flightsListSize];
      depTimeOrder=new int[flightsListSize];
      crsArrTimeOrder=new int[flightsListSize];
      arrTimeOrder=new int[flightsListSize];
      distanceOrder=new int[flightsListSize];
      cancelledOrder=new int[flightsListSize];
      divertedOrder=new int[flightsListSize];
      iataCodeMarketingAirlineOrder=new int[flightsListSize];
      originOrder=new int[flightsListSize];
      originCityNameOrder=new int[flightsListSize];
      originStateOrder=new int[flightsListSize];
      destOrder=new int[flightsListSize];
      destCityNameOrder=new int[flightsListSize];
      destStateOrder=new int[flightsListSize];

      toOrderInt.put("flightDate",flightDateOrder);
      toOrderInt.put("flightNumberMarketingAirline",flightNumberMarketingAirlineOrder);
      toOrderInt.put("originWac",originWacOrder);
      toOrderInt.put("destWac",destWacOrder);
      toOrderInt.put("crsDepTime",crsDepTimeOrder);
      toOrderInt.put("depTime",depTimeOrder);
      toOrderInt.put("crsArrTime",crsArrTimeOrder);
      toOrderInt.put("arrTime",arrTimeOrder);
      toOrderInt.put("distance",distanceOrder);
      toOrderBool.put("cancelled",cancelledOrder);
      toOrderBool.put("diverted",divertedOrder);
      toOrderStr.put("iataCodeMarketingAirline",iataCodeMarketingAirlineOrder);
      toOrderStr.put("origin",originOrder);
      toOrderStr.put("originCityName",originCityNameOrder);
      toOrderStr.put("originState",originStateOrder);
      toOrderStr.put("dest",destOrder);
      toOrderStr.put("destCityName",destCityNameOrder);
      toOrderStr.put("destState",destStateOrder);

      HashMap<String,ArrayList<Integer>>carrierInt=new HashMap<String,ArrayList<Integer>>();
      HashMap<String,ArrayList<Integer>>orderListInt=new HashMap<String,ArrayList<Integer>>();
      for(String i:toOrderInt.keySet()){
        carrierInt.put(i,new ArrayList<Integer>());
        orderListInt.put(i,new ArrayList<Integer>());
      }
      HashMap<String,int[]>boolHead=new HashMap<String,int[]>();
      final int BOOL_HEAD_START=0;
      final int BOOL_HEAD_END=1;
      for(String i:toOrderBool.keySet()){
        int[]boolHeadIndex={0,flightsListSize-1};
        boolHead.put(i,boolHeadIndex);
      }
      HashMap<String,ArrayList<String>>carrierStr=new HashMap<String,ArrayList<String>>();
      HashMap<String,ArrayList<Integer>>orderListStr=new HashMap<String,ArrayList<Integer>>();
      for(String i:toOrderStr.keySet()){
        carrierStr.put(i,new ArrayList<String>());
        orderListStr.put(i,new ArrayList<Integer>());
      }
      System.out.println("ARRAY INITIALIZED!");
      for(int i=0,length=flightsListSize;i<length;i++){
        flights[i]=flightsList.get(i);
        final Flight ELEMENT=flights[i];

        for(String j:toOrderInt.keySet()){
            ArrayList<Integer>carrier=carrierInt.get(j);
            int value=ELEMENT.propertiesInt.get(j);
            int tempInt=binarySearch(carrier,value);
            carrier.add(tempInt,value);
            orderListInt.get(j).add(tempInt,ELEMENT.propertiesInt.get("id"));
        }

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

        for(String j:toOrderStr.keySet()){
          ArrayList<String>carrier=carrierStr.get(j);
          String value=ELEMENT.propertiesStr.get(j);

          int tempInt=binarySearch(carrier,value);
          carrier.add(tempInt,value);
          orderListStr.get(j).add(tempInt,ELEMENT.propertiesInt.get("id"));
        }

      };
      System.out.println("ARRAY SORTED!");
      for(int i=0,length=flightsListSize;i<length;i++){
        for(String j:toOrderInt.keySet()){
          toOrderInt.get(j)[i]=orderListInt.get(j).get(i);
        }
        for(String j:toOrderStr.keySet()){
          toOrderStr.get(j)[i]=orderListStr.get(j).get(i);
        }
      };

      System.out.println("ARRAY LOADED!");

      flightReader.close();

    } catch (FileNotFoundException e){
      e.printStackTrace();
    }
  }
  // Binary search: halve the range each time to find where a value belongs in a sorted list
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

  // True if value0 comes before value1 alphabetically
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

  // Builds the numbers for a chart after applying the chosen filters.
  // This short version passes defaults to the full version below.
  public Object getGraphData(String filterType, String dateRange, String thirdParam, String chartType) {
    return getGraphData(filterType, dateRange, thirdParam, chartType, "N/A", "N/A", "");
  }

  public Object getGraphData(String filterType, String dateRange, String thirdParam, String chartType,
                            String direction, String magnitude, String wacFilter) {
    if (chartType.equals("distance-based")) {
      ArrayList<Float> distances = new ArrayList<Float>();
      ArrayList<String> labels = new ArrayList<String>();
      HashMap<String, Integer> airportFlightCounts = new HashMap<String, Integer>();

      if (!magnitude.equals("N/A")) {
        for (Flight flight : flights) {
          String label = "";
          if (thirdParam.equals("Origin")) {
            label = flight.origin + " (" + flight.originState + ")";
          } else {
            label = flight.dest + " (" + flight.destState + ")";
          }

          if (airportFlightCounts.containsKey(label)) {
            airportFlightCounts.put(label, airportFlightCounts.get(label) + 1);
          } else {
            airportFlightCounts.put(label, 1);
          }
        }
      }

      for (Flight flight : flights) {
        if (!dateRange.equals("N/A")) {
          String flightDateStr = formatFlightDate(flight.flightDate);
          String flightRange = getDateRange(flightDateStr);
          if (!flightRange.equals(dateRange)) continue;
        }

        if (filterType.equals("Cancelled") && !flight.cancelled) continue;
        if (filterType.equals("Diverted") && !flight.diverted) continue;

        String label = "";
        if (thirdParam.equals("Origin")) {
          label = flight.origin + " (" + flight.originState + ")";

          if (wacFilter.length() > 0 && !String.valueOf(flight.originWac).equals(wacFilter)) {
            continue;
          }
        } else {
          label = flight.dest + " (" + flight.destState + ")";

          if (wacFilter.length() > 0 && !String.valueOf(flight.destWac).equals(wacFilter)) {
            continue;
          }
        }

        if (!direction.equals("N/A")) {
          String airportCode = thirdParam.equals("Origin") ? flight.origin : flight.dest;
          boolean matchesDirection = false;

          if (airportCoordinates.containsKey(airportCode)) {
            float[] coords = airportCoordinates.get(airportCode);
            float x = coords[0];
            float y = coords[1];

            if (direction.equals("East") && x >= 0.6) matchesDirection = true;
            else if (direction.equals("West") && x <= 0.4) matchesDirection = true;
            else if (direction.equals("North") && y <= 0.5) matchesDirection = true;
            else if (direction.equals("South") && y >= 0.5) matchesDirection = true;
          }

          if (!matchesDirection) continue;
        }

        if (!magnitude.equals("N/A") && airportFlightCounts.containsKey(label)) {
          int flightCount = airportFlightCounts.get(label);

          if (magnitude.equals("High") && flightCount < 50) continue;
          else if (magnitude.equals("Medium") && (flightCount < 20 || flightCount >= 50)) continue;
          else if (magnitude.equals("Low") && flightCount >= 20) continue;
        }

        if (!labels.contains(label)) {
          labels.add(label);
          distances.add((float)flight.distance);
        }
      }

      float[][] result = new float[2][distances.size()];
      for (int i = 0; i < distances.size(); i++) {
        result[0][i] = i;
        result[1][i] = distances.get(i);
      }

      return result;
    } else {
      int[] data = new int[6];

      for (Flight flight : flights) {
        if (!dateRange.equals("N/A")) {
          String flightDateStr = formatFlightDate(flight.flightDate);
          String flightRange = getDateRange(flightDateStr);
          if (!flightRange.equals(dateRange)) continue;
        }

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

        if (filterType.equals("Cancelled") && !flight.cancelled) continue;
        if (filterType.equals("Diverted") && !flight.diverted) continue;

        if (wacFilter.length() > 0) {
          if (!String.valueOf(flight.originWac).equals(wacFilter) &&
              !String.valueOf(flight.destWac).equals(wacFilter)) {
            continue;
          }
        }

        if (!direction.equals("N/A")) {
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

        incrementBucket(data, flight.distance);
      }

      return data;
    }
  }

  // Counts a flight into its distance band (0-999, 1000-1999 and so on)
  private void incrementBucket(int[] data, int distance) {
    if (distance < 1000) data[0]++;
    else if (distance < 2000) data[1]++;
    else if (distance < 3000) data[2]++;
    else if (distance < 4000) data[3]++;
    else if (distance < 5000) data[4]++;
    else data[5]++;
  }

  public String[] getAirportFilterOptions() {
    return new String[]{"Origin", "Destination"};
  }

  // Every airport once, in alphabetical order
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

  // Longest flight, used to scale the graphs
  public float getMaxDistance() {
    float max = 0;
    for (Flight flight : flights) {
      if (flight.distance > max) {
        max = flight.distance;
      }
    }
    return max;
  }

  // How many matching flights fall in each distance band
  public int[] getDistributionData(String filterType, String dateRange, String distanceRange) {
    return getDistributionData(filterType, dateRange, distanceRange, "N/A", "N/A", "N/A", "");
  }

  public int[] getDistributionData(String filterType, String dateRange, String distanceRange,
                                  String viewType, String direction, String magnitude, String wacFilter) {
    int[] data = new int[6];

    for (Flight flight : flights) {
      if (!dateRange.equals("N/A")) {
        String flightDateStr = formatFlightDate(flight.flightDate);
        String flightRange = getDateRange(flightDateStr);
        if (!flightRange.equals(dateRange)) continue;
      }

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

      if (filterType.equals("Cancelled") && !flight.cancelled) continue;
      if (filterType.equals("Diverted") && !flight.diverted) continue;

      if (!viewType.equals("N/A")) {
      }

      if (wacFilter.length() > 0) {
        if (!String.valueOf(flight.originWac).equals(wacFilter) &&
            !String.valueOf(flight.destWac).equals(wacFilter)) {
          continue;
        }
      }

      if (!direction.equals("N/A")) {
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

      incrementBucket(data, flight.distance);
    }

    return data;
  }

  // Turns a number like 20220115 into "01/15/2022"
  private String formatFlightDate(int dateInt) {
    String dateStr = String.valueOf(dateInt);
    return dateStr.substring(4, 6) + "/" +
           dateStr.substring(6) + "/" +
           dateStr.substring(0, 4);
  }

  private String getDateRange(String date) {
    try {
      SimpleDateFormat sdf = new SimpleDateFormat("MM/dd/yyyy");
      Date dateObj = sdf.parse(date);

      return sdf.format(dateObj);
    } catch (Exception e) {
      return "N/A";
    }
  }

  // Options for the dropdown menus
  public String[] getUniqueDateRanges() {
    Set<String> uniqueDates = new HashSet<String>();
    uniqueDates.add("N/A");

    List<String> datesList = new ArrayList<String>();

    for (Flight flight : flights) {
      String date = formatFlightDate(flight.flightDate);
      if (!datesList.contains(date) && !date.equals("N/A")) {
        datesList.add(date);
      }
    }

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

    uniqueDates.addAll(datesList);

    String[] dateRanges = uniqueDates.toArray(new String[0]);

    return dateRanges;
  }

  public String[] getUniqueDistanceRanges() {
    Set<String> uniqueRanges = new HashSet<String>();
    uniqueRanges.add("N/A");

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

    String[] distanceRanges = uniqueRanges.toArray(new String[0]);
    Arrays.sort(distanceRanges, (a, b) -> {
      if (a.equals("N/A")) return -1;
      if (b.equals("N/A")) return 1;
      return extractMinDistance(a) - extractMinDistance(b);
    });

    return distanceRanges;
  }

  private int extractMinDistance(String range) {
    if (range.equals("N/A")) return -1;
    return Integer.parseInt(range.split("km")[0].trim());
  }

  // One distance figure per airport. Note: (old + new) / 2 is not a true average,
  // because later flights count for more than earlier ones.
  public ArrayList<AirportDistanceData> getAirportData(String filterType, String dateRange, String distanceRange, String viewType) {
    ArrayList<AirportDistanceData> result = new ArrayList<AirportDistanceData>();
    HashMap<String, Integer> airportDistances = new HashMap<String, Integer>();

    for (Flight flight : flights) {
      if (!dateRange.equals("N/A")) {
        String flightDateStr = formatFlightDate(flight.flightDate);
        String flightRange = getDateRange(flightDateStr);
        if (!flightRange.equals(dateRange)) continue;
      }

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

      if (filterType.equals("Cancelled") && !flight.cancelled) continue;
      if (filterType.equals("Diverted") && !flight.diverted) continue;

      String airport, state;

      if (viewType.equals("N/A")) {
        airport = flight.origin;
        state = flight.originState;
        String originKey = airport + " (" + state + ")";

        if (!airportDistances.containsKey(originKey)) {
          airportDistances.put(originKey, flight.distance);
        } else {
          int currentTotal = airportDistances.get(originKey);
          airportDistances.put(originKey, (currentTotal + flight.distance) / 2);
        }

        airport = flight.dest;
        state = flight.destState;
        String destKey = airport + " (" + state + ")";

        if (!airportDistances.containsKey(destKey)) {
          airportDistances.put(destKey, flight.distance);
        } else {
          int currentTotal = airportDistances.get(destKey);
          airportDistances.put(destKey, (currentTotal + flight.distance) / 2);
        }

        continue;
      }

      airport = viewType.equals("Arrivals") ? flight.dest : flight.origin;
      state = viewType.equals("Arrivals") ? flight.destState : flight.originState;

      String key = airport + " (" + state + ")";
      if (!airportDistances.containsKey(key)) {
        airportDistances.put(key, flight.distance);
      } else {
        int currentTotal = airportDistances.get(key);
        airportDistances.put(key, (currentTotal + flight.distance) / 2);
      }
    }

    for (Map.Entry<String, Integer> entry : airportDistances.entrySet()) {
      result.add(new AirportDistanceData(entry.getKey(), entry.getValue()));
    }

    return result;
  }

  // A small pair: airport name and its distance figure
  public class AirportDistanceData {
    public String airport;
    public int distance;

    public AirportDistanceData(String airport, int distance) {
      this.airport = airport;
      this.distance = distance;
    }
  }

  public int getFlightDataCount() {
    return flights.length;
  }

  public FlightDataWrapper getFlightDataAt(int index) {
    if (index >= 0 && index < flights.length) {
      return new FlightDataWrapper(flights[index]);
    }
    return null;
  }

  public Flight[] getFlights() {
    return flights;
  }
}

// Gives other tabs read-only access to a flight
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
}
