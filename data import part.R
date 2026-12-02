install.packages(c("DBI", "RPostgres", "readr"))

library(DBI)
library(RPostgres)
library(readr)

#1. Read CSV
credit_card=read_csv("C:\\Users\\ggron\\OneDrive\\Desktop\\Data Analyst Project (GitHub)\\Credit Card Default Raw Data\\dataset.csv")
credit_card_clear=credit_card
View(credit_card);View(credit_card_clear)
names(credit_card_clear)=tolower(gsub("[ .]+", "_", trimws(names(credit_card_clear))))

#2.Connect to PostgreSQL
con=dbConnect(
  RPostgres::Postgres(),
  dbname="credit_card_default",
  host="localhost",
  port = 5432,
  user = "postgres",
  password = "PASSWORD"
)

#3. Built table,input dataset
dbWriteTable(con,name = "credit_card_raw",value = credit_card_clear,overwrite = TRUE)

#4. Disconnect
dbDisconnect(con)


# 1. 重新读取原始 CSV（恢复原本的列名）
df=read_csv("dataset.csv")

# 2. 强烈建议：把原列名统一转成小写（比如 credit_limit, education），写 SQL 不用加双引号
names(df)=tolower(names(df))

# 3. 覆盖写回 PostgreSQL
dbWriteTable(con, "credit_card_raw", df, overwrite = TRUE)
