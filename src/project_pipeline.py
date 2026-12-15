"""Self-contained local pipeline for the Zomato BI internship training project."""
from pathlib import Path
import json
import numpy as np
import pandas as pd
from joblib import dump
from sklearn.model_selection import train_test_split
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LinearRegression, LogisticRegression
from sklearn.tree import DecisionTreeRegressor, DecisionTreeClassifier
from sklearn.ensemble import RandomForestRegressor, GradientBoostingRegressor, RandomForestClassifier, GradientBoostingClassifier
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score, accuracy_score, precision_score, recall_score, f1_score, roc_auc_score

TABLES = ["cities","customers","restaurants","menu","delivery_partners","promotions","orders","order_items","payments","customer_feedback","weather","traffic"]
PK = {"cities":"CityID","customers":"CustomerID","restaurants":"RestaurantID","menu":"FoodItemID","delivery_partners":"DeliveryPartnerID","promotions":"PromotionID","orders":"OrderID","order_items":"OrderItemID","payments":"PaymentID","customer_feedback":"FeedbackID","weather":"WeatherID","traffic":"TrafficID"}
DATES = {"customers":["RegistrationDate"],"delivery_partners":["JoiningDate"],"promotions":["StartDate","EndDate"],"orders":["OrderDate"],"payments":["PaymentDate"],"weather":["Date"],"traffic":["Date"]}

def parse_date(s):
    try: return pd.to_datetime(s, errors="coerce", format="mixed")
    except TypeError: return s.apply(lambda x: pd.to_datetime(x, errors="coerce"))

def clean_tables(root):
    raw, out = root/"data/raw", root/"data/cleaned"
    out.mkdir(parents=True, exist_ok=True)
    t, audit = {}, []
    for name in TABLES:
        df = pd.read_csv(raw/f"{name}.csv")
        n = len(df)
        df.columns = df.columns.str.strip()
        for c in df.select_dtypes("object"):
            df[c] = df[c].astype("string").str.strip().replace({"":pd.NA,"nan":pd.NA})
        exact = int(df.duplicated().sum()); df = df.drop_duplicates()
        dup_pk = int(df[PK[name]].duplicated().sum()); df = df.drop_duplicates(PK[name])
        if "City" in df: df["City"] = df["City"].replace({"Bangalore":"Bengaluru","bangalore":"Bengaluru"})
        for c in DATES.get(name,[]): df[c] = parse_date(df[c])
        for c in df.columns:
            if c.lower() in {"age","rating","averagecost","price","preparationtime","calories","completeddeliveries","averagedeliverytime","deliverytimeminutes","foodcost","deliveryfee","discount","gst","finalamount","quantity","unitprice","totalprice","customerrating","deliveryrating","foodrating","temperature","rainfall","humidity","averagespeed","population","averageincome","latitude","longitude","totalorders","discountpercentage"}:
                df[c] = pd.to_numeric(df[c],errors="coerce")
        if name=="orders":
            for c in ["FoodCost","DeliveryFee","Discount","GST","FinalAmount"]: df.loc[df[c]<0,c]=np.nan
            df.loc[(df.DeliveryTimeMinutes<=0)|(df.DeliveryTimeMinutes>180),"DeliveryTimeMinutes"]=np.nan
        if name=="customers":
            df.loc[~df.Age.between(0,100),"Age"]=np.nan
            if "Phone" in df:
                df["Phone"]=df.Phone.astype("string").str.replace(r"\\D","",regex=True)
                df.loc[df.Phone.str.len()!=10,"Phone"]=pd.NA
            if "Pincode" in df:
                df["Pincode"]=df.Pincode.astype("string").str.replace(r"\\D","",regex=True)
                df.loc[df.Pincode.str.len()!=6,"Pincode"]=pd.NA
        if name in ["restaurants","delivery_partners"]:
            df.loc[~df.Rating.between(1,5),"Rating"]=np.nan
        for c in df.select_dtypes("number"):
            if c!="DeliveryTimeMinutes": df[c]=df[c].fillna(df[c].median())
        for c in df.select_dtypes(include=["object","string"]):
            if c not in ["Phone","Email","Pincode","Review","CouponCode"] and df[c].isna().any():
                m=df[c].mode()
                if len(m): df[c]=df[c].fillna(m.iloc[0])
        t[name]=df
        audit.append({"table":name,"raw_rows":n,"exact_duplicates_removed":exact,"duplicate_primary_keys_removed":dup_pk})
    t["orders"]=t["orders"][t["orders"].CustomerID.isin(t["customers"].CustomerID)&t["orders"].RestaurantID.isin(t["restaurants"].RestaurantID)&t["orders"].DeliveryPartnerID.isin(t["delivery_partners"].DeliveryPartnerID)&(t["orders"].CouponCode.isna()|t["orders"].CouponCode.isin(t["promotions"].CouponCode))]
    oids=set(t["orders"].OrderID)
    t["order_items"]=t["order_items"][t["order_items"].OrderID.isin(oids)&t["order_items"].FoodItemID.isin(t["menu"].FoodItemID)]
    for n in ["payments","customer_feedback"]: t[n]=t[n][t[n].OrderID.isin(oids)]
    for n,df in t.items(): df.to_csv(out/f"{n}.csv",index=False)
    (root/"outputs").mkdir(exist_ok=True)
    pd.DataFrame(audit).to_csv(root/"outputs/data_quality_summary.csv",index=False)
    return t

def make_features(root):
    p=root/"data/cleaned"; a=root/"data/analytics"; a.mkdir(parents=True,exist_ok=True)
    read=lambda n:pd.read_csv(p/f"{n}.csv")
    o,c,r,d,oi,w,tr=[read(x) for x in ["orders","customers","restaurants","delivery_partners","order_items","weather","traffic"]]
    o["OrderDate"]=pd.to_datetime(o.OrderDate,errors="coerce")
    c["RegistrationDate"]=pd.to_datetime(c.RegistrationDate,errors="coerce")
    w["Date"]=pd.to_datetime(w.Date,errors="coerce"); tr["Date"]=pd.to_datetime(tr.Date,errors="coerce")
    o["OrderHour"]=pd.to_datetime(o.OrderTime,errors="coerce").dt.hour
    o["IsWeekend"]=(o.OrderDate.dt.dayofweek>=5).astype(int)
    o["PeakHour"]=(o.OrderHour.between(12,14)|o.OrderHour.between(19,22)).astype(int)
    basket=oi.groupby("OrderID").agg(BasketItems=("Quantity","sum"),BasketValue=("TotalPrice","sum")).reset_index()
    w=w.groupby(["City","Date"]).agg(Temperature=("Temperature","mean"),Rainfall=("Rainfall","mean"),Humidity=("Humidity","mean"),WeatherCondition=("WeatherCondition","first")).reset_index()
    tr=tr.groupby(["City","Date"]).agg(AverageSpeed=("AverageSpeed","mean"),TrafficLevel=("TrafficLevel","first")).reset_index()
    b=o.merge(c[["CustomerID","Age","Gender","City","Membership","RegistrationDate","PreferredCuisine"]],on="CustomerID",how="left",suffixes=("","_customer"))
    b=b.merge(r[["RestaurantID","Cuisine","City","Rating","AverageCost"]],on="RestaurantID",how="left",suffixes=("_customer","_restaurant"))
    b=b.merge(d[["DeliveryPartnerID","VehicleType","Rating","AverageDeliveryTime","CompletedDeliveries"]],on="DeliveryPartnerID",how="left",suffixes=("","_partner"))
    b=b.merge(basket,on="OrderID",how="left")
    b=b.merge(w,left_on=["City_restaurant","OrderDate"],right_on=["City","Date"],how="left").drop(columns=["City","Date"],errors="ignore")
    b=b.merge(tr,left_on=["City_restaurant","OrderDate"],right_on=["City","Date"],how="left",suffixes=("","_traffic")).drop(columns=["City","Date"],errors="ignore")
    b["CustomerTenureDays"]=(b.OrderDate-b.RegistrationDate).dt.days.clip(lower=0)
    b["TrafficScore"]=b.TrafficLevel.map({"Low":1,"Moderate":2,"High":3,"Severe":4}).fillna(2)
    b["RainImpact"]=np.select([b.Rainfall.fillna(0).eq(0),b.Rainfall.fillna(0).lt(5),b.Rainfall.fillna(0).lt(20)],[0,1,2],default=3)
    b["BasketItems"]=b.BasketItems.fillna(1); b["BasketValue"]=b.BasketValue.fillna(b.FinalAmount)
    b["AverageBasketValue"]=b.groupby("CustomerID").FinalAmount.transform("mean")
    b["CustomerLifetimeValue"]=b.groupby("CustomerID").FinalAmount.cumsum()
    b.to_csv(a/"order_level_features.csv",index=False)
    maxd=o.OrderDate.max(); cutoff=maxd-pd.Timedelta(days=60)
    before=o[o.OrderDate<=cutoff]; after=o[(o.OrderDate>cutoff)&(o.OrderDate<=maxd)]
    ch=before.groupby("CustomerID").agg(OrderCount=("OrderID","nunique"),TotalSpend=("FinalAmount","sum"),AvgOrderValue=("FinalAmount","mean"),LastOrderDate=("OrderDate","max"),FirstOrderDate=("OrderDate","min"),AvgDeliveryTime=("DeliveryTimeMinutes","mean"),CancelledOrders=("OrderStatus",lambda x:(x=="Cancelled").sum()),LateOrders=("OrderStatus",lambda x:(x=="Delivered Late").sum())).reset_index()
    ch["DaysSinceLastOrder"]=(cutoff-ch.LastOrderDate).dt.days
    ch["CustomerTenureDays"]=(cutoff-ch.FirstOrderDate).dt.days.clip(lower=0)
    ch["Churn60d"]=(~ch.CustomerID.isin(set(after.CustomerID))).astype(int)
    ch=ch.merge(c[["CustomerID","Age","Gender","City","Membership","PreferredCuisine"]],on="CustomerID",how="left")
    ch["SnapshotDate"]=cutoff
    ch.to_csv(a/"customer_churn_features.csv",index=False)
    return b,ch

def make_preprocessor(X):
    nums=[c for c in X if pd.api.types.is_numeric_dtype(X[c])]
    cats=[c for c in X if c not in nums]
    return ColumnTransformer([("num",Pipeline([("imp",SimpleImputer(strategy="median")),("scale",StandardScaler())]),nums),("cat",Pipeline([("imp",SimpleImputer(strategy="most_frequent")),("oh",OneHotEncoder(handle_unknown="ignore"))]),cats)])

def train_models(root,b,ch):
    out=root/"outputs/metrics"; models=root/"models"; out.mkdir(parents=True,exist_ok=True); models.mkdir(exist_ok=True)
    d=b[b.OrderStatus.isin(["Delivered","Delivered Late"])&b.DeliveryTimeMinutes.between(1,180)].copy()
    df=[c for c in ["FoodCost","DeliveryFee","Discount","FinalAmount","OrderHour","IsWeekend","PeakHour","Age","CustomerTenureDays","BasketItems","BasketValue","TrafficScore","RainImpact","Temperature","Rainfall","Humidity","AverageSpeed","AverageDeliveryTime","CompletedDeliveries","Rating","Rating_partner","AverageCost","Cuisine","VehicleType","City_restaurant","WeatherCondition","TrafficLevel","PaymentMethod"] if c in d]
    X=d[df].astype(object).where(pd.notna(d[df]),np.nan); y=d.DeliveryTimeMinutes
    for c in X:
        if X[c].dtype=="object": X[c]=X[c].apply(lambda v:str(v) if pd.notna(v) else np.nan)
    Xt,Xv,yt,yv=train_test_split(X,y,test_size=.2,random_state=42)
    reg={"Linear Regression":LinearRegression(),"Decision Tree":DecisionTreeRegressor(max_depth=12,min_samples_leaf=8,random_state=42),"Random Forest":RandomForestRegressor(n_estimators=120,min_samples_leaf=3,n_jobs=-1,random_state=42),"Gradient Boosting":GradientBoostingRegressor(n_estimators=100,max_depth=3,learning_rate=.05,random_state=42)}
    rows=[]; fitted={}
    for name,est in reg.items():
        pipe=Pipeline([("prep",make_preprocessor(X)),("model",est)]); pipe.fit(Xt,yt); pr=pipe.predict(Xv); fitted[name]=pipe
        rows.append({"model":name,"MAE":mean_absolute_error(yv,pr),"RMSE":mean_squared_error(yv,pr)**.5,"R2":r2_score(yv,pr)})
    comp=pd.DataFrame(rows).sort_values("RMSE"); comp.to_csv(out/"delivery_model_comparison.csv",index=False)
    best=fitted[comp.iloc[0].model]; dump(best,models/"delivery_time_best_model.joblib",compress=3)
    # Churn classifiers
    cf=[c for c in ["OrderCount","TotalSpend","AvgOrderValue","DaysSinceLastOrder","CustomerTenureDays","AvgDeliveryTime","CancelledOrders","LateOrders","Age","Gender","City","Membership","PreferredCuisine"] if c in ch]
    X=ch[cf].astype(object).where(pd.notna(ch[cf]),np.nan); y=ch.Churn60d.astype(int)
    for c in X:
        if X[c].dtype=="object": X[c]=X[c].apply(lambda v:str(v) if pd.notna(v) else np.nan)
    Xt,Xv,yt,yv=train_test_split(X,y,test_size=.2,random_state=42,stratify=y)
    cls={"Logistic Regression":LogisticRegression(max_iter=1000,class_weight="balanced"),"Decision Tree":DecisionTreeClassifier(max_depth=8,class_weight="balanced",random_state=42),"Random Forest":RandomForestClassifier(n_estimators=120,class_weight="balanced",n_jobs=-1,random_state=42),"Gradient Boosting":GradientBoostingClassifier(n_estimators=100,max_depth=2,learning_rate=.05,random_state=42)}
    rows=[]; fitted={}
    for name,est in cls.items():
        pipe=Pipeline([("prep",make_preprocessor(X)),("model",est)]); pipe.fit(Xt,yt); pr=pipe.predict(Xv); prob=pipe.predict_proba(Xv)[:,1]; fitted[name]=pipe
        rows.append({"model":name,"Accuracy":accuracy_score(yv,pr),"Precision":precision_score(yv,pr,zero_division=0),"Recall":recall_score(yv,pr,zero_division=0),"F1":f1_score(yv,pr,zero_division=0),"ROC_AUC":roc_auc_score(yv,prob)})
    compc=pd.DataFrame(rows).sort_values("F1",ascending=False); compc.to_csv(out/"churn_model_comparison.csv",index=False)
    dump(fitted[compc.iloc[0].model],models/"customer_churn_best_model.joblib",compress=3)
    (out/"run_summary.json").write_text(json.dumps({"delivery":comp.to_dict("records"),"churn":compc.to_dict("records"),"churn_rate":float(y.mean()),"snapshot_date":str(pd.to_datetime(ch.SnapshotDate).max().date())},indent=2))
    return comp,compc

def run(root="."):
    root=Path(root).resolve()
    clean_tables(root)
    b,ch=make_features(root)
    return train_models(root,b,ch)

if __name__=="__main__":
    a,b=run()
    print("Delivery comparison:\n",a.to_string(index=False))
    print("Churn comparison:\n",b.to_string(index=False))
