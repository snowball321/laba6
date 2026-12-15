package main

import (
	"bufio"
	"context"
	"database/sql"
	"embed"
	"fmt"
	"log"
	"os"
	"strconv"
	"strings"
	"text/tabwriter"
	"time"

	_ "github.com/lib/pq"
)

//go:embed sql/*.sql
var files embed.FS

type report struct{ title, prompt, fallback string }

var menu = []report{
	{"Расписание и результаты плей-офф", "", ""},
	{"Карты матча", "ID матча", "2400791"},
	{"Путь команды", "Название команды", "THE ONE"},
	{"Процент побед на картах", "", ""},
	{"Популярность карт", "Минимум игр", "2"},
	{"Самая длинная карта по раундам", "", ""},
	{"Статистика по стадиям", "", ""},
	{"Команды с положительной разницей раундов", "", ""},
	{"Лидеры каждой карты по разнице раундов", "", ""},
	{"Итог финала", "", ""},
}

func connect() (*sql.DB, error) {
	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		dsn = "host=/var/run/postgresql dbname=laba6 sslmode=disable"
	}
	return sql.Open("postgres", dsn)
}

func initialize(db *sql.DB) error {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()
	tx, err := db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	for _, name := range []string{"schema", "data"} {
		script, err := files.ReadFile("sql/" + name + ".sql")
		if err != nil {
			return err
		}
		if _, err = tx.ExecContext(ctx, string(script)); err != nil {
			return fmt.Errorf("%s: %w", name, err)
		}
	}
	return tx.Commit()
}

func query(db *sql.DB, n int, value string) ([][]string, error) {
	if n < 1 || n > len(menu) {
		return nil, fmt.Errorf("нет такого запроса")
	}
	script, err := files.ReadFile(fmt.Sprintf("sql/%02d.sql", n))
	if err != nil {
		return nil, err
	}
	var args []any
	switch n {
	case 2, 5:
		number, err := strconv.Atoi(value)
		if err != nil || number < 1 {
			return nil, fmt.Errorf("введите положительное целое число")
		}
		args = append(args, number)
	case 3:
		args = append(args, value)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	rows, err := db.QueryContext(ctx, string(script), args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	columns, err := rows.Columns()
	if err != nil {
		return nil, err
	}
	table := [][]string{columns}
	for rows.Next() {
		cells := make([]sql.NullString, len(columns))
		dest := make([]any, len(columns))
		for i := range cells {
			dest[i] = &cells[i]
		}
		if err := rows.Scan(dest...); err != nil {
			return nil, err
		}
		line := make([]string, len(columns))
		for i, c := range cells {
			line[i] = c.String
			if !c.Valid {
				line[i] = "—"
			}
		}
		table = append(table, line)
	}
	return table, rows.Err()
}

func main() {
	log.SetFlags(0)
	db, err := connect()
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()
	if err := initialize(db); err != nil {
		log.Fatal("Проверьте базу laba6 и DATABASE_URL: ", err)
	}
	input := bufio.NewScanner(os.Stdin)
	for {
		fmt.Println("\nPGL Major Singapore 2026 — плей-офф")
		for i, item := range menu {
			fmt.Printf("%2d. %s\n", i+1, item.title)
		}
		fmt.Print(" 0. Выход\nВыбор: ")
		if !input.Scan() {
			break
		}
		n, err := strconv.Atoi(strings.TrimSpace(input.Text()))
		if err != nil || n < 0 || n > len(menu) {
			fmt.Println("Введите число от 0 до 10")
			continue
		}
		if n == 0 {
			break
		}
		item := menu[n-1]
		value := item.fallback
		if item.prompt != "" {
			fmt.Printf("%s [Enter — %s]: ", item.prompt, value)
			if !input.Scan() {
				break
			}
			if s := strings.TrimSpace(input.Text()); s != "" {
				value = s
			}
		}
		table, err := query(db, n, value)
		if err != nil {
			fmt.Println(err)
			continue
		}
		if len(table) == 1 {
			fmt.Println("Нет данных")
			continue
		}
		out := tabwriter.NewWriter(os.Stdout, 0, 4, 3, ' ', 0)
		for _, line := range table {
			fmt.Fprintln(out, strings.Join(line, "\t"))
		}
		out.Flush()
	}
	if err := input.Err(); err != nil {
		log.Fatal(err)
	}
}
