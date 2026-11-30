import pandas as pd
import numpy as np
from sklearn.model_selection import StratifiedKFold, GridSearchCV, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.compose import ColumnTransformer
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler, OneHotEncoder, label_binarize
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import f1_score, roc_auc_score, accuracy_score, recall_score

raw_df = pd.read_csv(r'e:\Ai_model\healthmate-ai\ml\data\sleep_health_raw.csv')
raw_df['Sleep Disorder'] = raw_df['Sleep Disorder'].fillna('Normal')
raw_df['BMI Category'] = raw_df['BMI Category'].replace({'Normal Weight': 'Normal'})
bp_split = raw_df['Blood Pressure'].str.split('/', expand=True)
raw_df['systolic_bp'] = bp_split[0].astype(float)
raw_df['diastolic_bp'] = bp_split[1].astype(float)

rename_cols = {
    'Gender': 'gender', 'Age': 'age', 'Occupation': 'occupation',
    'Sleep Duration': 'sleep_duration', 'Quality of Sleep': 'quality_of_sleep',
    'Physical Activity Level': 'physical_activity', 'Stress Level': 'stress_level',
    'BMI Category': 'bmi_category', 'Heart Rate': 'heart_rate', 'Daily Steps': 'daily_steps'
}
raw_df = raw_df.rename(columns=rename_cols)
features_full = [
    'gender', 'age', 'occupation', 'sleep_duration', 'quality_of_sleep',
    'physical_activity', 'stress_level', 'bmi_category', 'systolic_bp',
    'diastolic_bp', 'heart_rate', 'daily_steps'
]
features_reduced = [
    'gender', 'age', 'occupation',
    'physical_activity', 'bmi_category', 'systolic_bp',
    'diastolic_bp', 'heart_rate', 'daily_steps'
]
label_mapping = {'Normal': 0, 'Sleep Apnea': 1, 'Insomnia': 2}
raw_df['label'] = raw_df['Sleep Disorder'].map(label_mapping)
df_dedup = raw_df.drop_duplicates(subset=features_full + ['label']).copy()

df_train_raw, df_test = train_test_split(
    df_dedup, test_size=0.20, random_state=42, stratify=df_dedup['label']
)

def resolve_conflicts_on_subset(df_sub, full_raw_df, feature_cols):
    records = []
    for feat_vals, group in df_sub.groupby(feature_cols):
        if len(group) == 1:
            records.append(group.iloc[0])
        else:
            raw_match = full_raw_df[(full_raw_df[feature_cols] == list(feat_vals)).all(axis=1)]
            counts = raw_match['label'].value_counts()
            if len(counts) > 1 and counts.iloc[0] > counts.iloc[1]:
                maj_label = counts.index[0]
                matching = group[group['label'] == maj_label]
                if len(matching) > 0:
                    records.append(matching.iloc[0])
                else:
                    records.append(group.iloc[0])
            elif len(counts) == 1:
                records.append(group[group['label'] == counts.index[0]].iloc[0])
    df_res = pd.DataFrame(records)
    return df_res

def eval_nested_cv(df_tr_raw, feature_set):
    outer_cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
    inner_cv = StratifiedKFold(n_splits=3, shuffle=True, random_state=42)
    
    num_cols = [c for c in ['age', 'sleep_duration', 'quality_of_sleep', 'physical_activity', 'stress_level', 'systolic_bp', 'diastolic_bp', 'heart_rate', 'daily_steps'] if c in feature_set]
    cat_cols = ['gender', 'occupation', 'bmi_category']
    
    param_grid = {'classifier__C': [0.01, 0.1, 1.0, 5.0]}
    
    macro_f1s = []
    macro_aucs = []
    
    for tr_idx, val_idx in outer_cv.split(df_tr_raw, df_tr_raw['label']):
        outer_tr_raw = df_tr_raw.iloc[tr_idx]
        outer_val = df_tr_raw.iloc[val_idx] # outer validation kept un-resolved!
        
        outer_tr_clean = resolve_conflicts_on_subset(outer_tr_raw, raw_df, feature_set)
        
        prep = ColumnTransformer([
            ('num', Pipeline([('imp', SimpleImputer(strategy='median')), ('scale', StandardScaler())]), num_cols),
            ('cat', Pipeline([('imp', SimpleImputer(strategy='most_frequent')), ('ohe', OneHotEncoder(handle_unknown='ignore', sparse_output=False))]), cat_cols)
        ])
        pipe = Pipeline([('prep', prep), ('classifier', LogisticRegression(class_weight='balanced', random_state=42, max_iter=1000))])
        
        grid = GridSearchCV(pipe, param_grid, cv=inner_cv, scoring='f1_macro', n_jobs=-1)
        grid.fit(outer_tr_clean[feature_set], outer_tr_clean['label'])
        best = grid.best_estimator_
        
        y_val_pred = best.predict(outer_val[feature_set])
        y_val_prob = best.predict_proba(outer_val[feature_set])
        
        macro_f1s.append(f1_score(outer_val['label'], y_val_pred, average='macro', zero_division=0))
        y_val_bin = label_binarize(outer_val['label'], classes=[0, 1, 2])
        macro_aucs.append(roc_auc_score(y_val_bin, y_val_prob, multi_class='ovr', average='macro'))
        
    return {
        'macro_f1_mean': round(float(np.mean(macro_f1s)), 4),
        'macro_f1_std': round(float(np.std(macro_f1s)), 4),
        'macro_auc_mean': round(float(np.mean(macro_aucs)), 4),
        'macro_auc_std': round(float(np.std(macro_aucs)), 4)
    }

res_full = eval_nested_cv(df_train_raw, features_full)
res_red = eval_nested_cv(df_train_raw, features_reduced)

print(f"FULL FEATURE SET (12 features):")
print(f"Nested CV Macro F1:  {res_full['macro_f1_mean']:.4f} +/- {res_full['macro_f1_std']:.4f}")
print(f"Nested CV Macro AUC: {res_full['macro_auc_mean']:.4f} +/- {res_full['macro_auc_std']:.4f}")

print(f"\nREDUCED FEATURE SET (9 features, without proxies):")
print(f"Nested CV Macro F1:  {res_red['macro_f1_mean']:.4f} +/- {res_red['macro_f1_std']:.4f}")
print(f"Nested CV Macro AUC: {res_red['macro_auc_mean']:.4f} +/- {res_red['macro_auc_std']:.4f}")
