import seaborn as sns
import csv
import pandas as pd
with open("SEQ_out_heat_matrix_1.csv") as f:
    dat = pd.DataFrame(csv.reader(f, delimiter=','))
    # print(dat)
    sns.heatmap(dat).figure.savefig("output.png")
