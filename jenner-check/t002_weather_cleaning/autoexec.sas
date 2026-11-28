/* cap input rows for the captured run */
options obs=100;

/* Stand-ins for the data the repo's import macros produce from the
   Central Weather Bureau CSV downloads. */
options dlcreatedir;
libname station './station';
libname weather './weather';

/* station list: C_ALTITUDE is blank for agricultural stations */
data station.all_station;
length scode $6 county $10 c_altitude $8;
infile datalines dsd truncover;
input scode $ county $ c_altitude $ altitude longitude latitude;
datalines;
C0A520,彰化縣,,48,120.5,24.0
C0A530,雲林縣,,30,120.4,23.7
466850,臺北市,5.3,5.3,121.5,25.0
467410,臺南市,14.0,14.0,120.2,23.0
467990,澎湖縣,10.7,10.7,119.6,23.5
467550,南投縣,2413.4,2413.4,120.9,23.5
;
run;

/* raw agricultural-station rows as PROC IMPORT returns them (text, VAR1-VAR13) */
data ag_climate;
length var1 $6 var2-var13 $12;
do s=1 to 2;
  var1=scan('C0A520 C0A530',s,' ');
  do d=1 to 15;
    var2=put(mdy(3,d,2019),yymmdd10.);
    var3=strip(put(18+d/5+s,5.1));
    var4=strip(put(24+d/5+s,5.1));
    var5=strip(put(12+d/5+s,5.1));
    var6=strip(put(70+d,5.1));
    var7=strip(put(2+mod(d,3),5.1));
    var8=strip(put(30*mod(d,12),5.1));
    var9=strip(put(mod(d,4)*2.5,5.1));
    var10=strip(put(4+mod(d,5),5.1));
    var11=strip(put(10+mod(d,7),5.1));
    var12=strip(put(2+mod(d,3)/2,5.1));
    var13=' ';
    if s=2 and d=7 then call missing(var3);
    output;
  end;
end;
drop s d;
run;

/* non-agricultural station rows, as left by %import_nag (merged with the station list) */
data weather.nag_climate;
length scode $6 county $10 date $10;
do s=1 to 3;
  scode=scan('466850 467410 467550',s,' ');
  county=scan('臺北市 臺南市 南投縣',s,' ');
  altitude=scan('5.3 14.0 2413.4',s,' ')+0;
  longitude=121; latitude=24;
  do d=1 to 10;
    date=put(mdy(3,d,2019),yymmdd10.);
    meanT=19+d/4+s; maxT=25+d/4+s; minT=13+d/4+s;
    RH=75+d; meanWS=1.5+mod(d,3); meanWD=20*d;
    SSH=3+mod(d,6); RAD=8+mod(d,9); EVAP=2+mod(d,4)/2;
    if s=2 and d=3 then meanT=99; /* unusual value, removed by the range check */
    output;
  end;
end;
drop s d;
run;
