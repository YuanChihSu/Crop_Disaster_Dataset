/* cap input rows for the captured run */
options obs=100;

/* Stand-in for the yearly damage tables that the repo's %csv_data macro
   builds from the council's CSV reports (damage.d92 ... damage.d110).
   Same columns as the macro's KEEP list; a few invented rows per year. */
libname damage '.';
%macro mock_years;
%do y=92 %to 110;
data damage.d&y.;
length COUNTY $12 DISASTER $30 MONTH $10 CROP $30 CROP_TYPE $12 CROP_GROUP $40 CROP_CLASS $40 BOTANICAL_NAME $40;
do i=1 to 4;
  YEAR=&y.+1911;
  COUNTY=scan('Yunlin Tainan Hualien Penghu',i,' ');
  DISASTER=scan('乾旱及高溫 強風及豪雨 寒流 颱風',i,' ');
  MONTH=put(i*3,z2.);
  CROP='Rice'; CROP_TYPE='Temporary'; CROP_GROUP='Cereals'; CROP_CLASS='Rice'; BOTANICAL_NAME='Oryza_sativa';
  FIELD_AREA=2*i+&y.-90;
  DAMAGED_PERCENTAGE=10*i;
  DAMAGED_AREA=FIELD_AREA*DAMAGED_PERCENTAGE/100;
  EST_LOSS_Q=1000*i;
  EST_LOSS_V=5000*i;
  output;
end;
drop i;
run;
%end;
%mend;
%mock_years;
