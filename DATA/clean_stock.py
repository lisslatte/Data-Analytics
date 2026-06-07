import pandas as pd

# Load the CSV file
file_path = "stock.csv"
df = pd.read_csv(file_path)

# Remove duplicates based on Product_ID, keeping the first occurrence
df_cleaned = df.drop_duplicates(subset="Product_ID", keep="first")

# Optional: remove rows with missing Product_ID
df_cleaned = df_cleaned.dropna(subset=["Product_ID"])

# Ensure Product_ID is integer type
df_cleaned["Product_ID"] = df_cleaned["Product_ID"].astype(int)

# Save the cleaned file
output_path = "stock_cleaned.csv"
df_cleaned.to_csv(output_path, index=False)

print(f"Cleaned data saved to {output_path}")
print(f"Original rows: {len(df)}, Cleaned rows: {len(df_cleaned)}")
