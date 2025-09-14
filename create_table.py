# populate_kpis.py
import random
from datetime import date
from dateutil.relativedelta import relativedelta

def generate_insert_statements():
    """Generates and prints SQL INSERT statements for the kpi_summary table."""
    
    categories = ['Electronics', 'Clothing', 'Beauty', 'Home Goods', 'Groceries']
    
    # Generate data for ~3.5 years (42 months * 5 categories = 210 rows)
    current_date = date(2021, 1, 1)
    end_date = date(2024, 7, 1)
    
    inserts = []

    while current_date < end_date:
        for category in categories:
            # Base values to make data somewhat realistic per category
            if category == 'Electronics':
                unit_sales = random.randint(800, 3000)
                avg_price = random.uniform(50.0, 400.0)
                stores = random.randint(150, 250)
            elif category == 'Clothing':
                unit_sales = random.randint(1000, 4000)
                avg_price = random.uniform(20.0, 100.0)
                stores = random.randint(200, 300)
            elif category == 'Beauty':
                unit_sales = random.randint(1500, 5000)
                avg_price = random.uniform(10.0, 80.0)
                stores = random.randint(250, 350)
            elif category == 'Home Goods':
                unit_sales = random.randint(400, 1500)
                avg_price = random.uniform(30.0, 200.0)
                stores = random.randint(180, 280)
            else: # Groceries
                unit_sales = random.randint(5000, 15000)
                avg_price = random.uniform(3.0, 15.0)
                stores = random.randint(300, 400)

            # Introduce some randomness and trends
            sales = unit_sales * avg_price * (1 + random.uniform(-0.1, 0.1))
            trips = int(unit_sales / random.uniform(1.8, 3.5))
            sales_per_trip = sales / trips if trips > 0 else 0
            units_per_trip = unit_sales / trips if trips > 0 else 0
            
            # Format for SQL INSERT statement
            sql_line = (
                f"INSERT INTO kpi_summary (period_date, product_category, sales_total, unit_sales_total, trips_total, "
                f"sales_per_trip, units_per_trip, avg_price_per_unit, stores_selling_total) VALUES "
                f"('{current_date.strftime('%Y-%m-%d')}', '{category}', {sales:.2f}, {unit_sales}, {trips}, "
                f"{sales_per_trip:.2f}, {units_per_trip:.2f}, {avg_price:.2f}, {stores});"
            )
            inserts.append(sql_line)

        current_date += relativedelta(months=1)
        
    print('\n'.join(inserts))

if __name__ == "__main__":
    generate_insert_statements()