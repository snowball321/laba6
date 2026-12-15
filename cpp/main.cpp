#include <postgresql/libpq-fe.h>
#include <charconv>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

using namespace std;
using Connection = unique_ptr<PGconn, decltype(&PQfinish)>;
using Result = unique_ptr<PGresult, decltype(&PQclear)>;

struct Report {
    string title, prompt, fallback;
};

const vector<Report> menu = {
    {"Расписание и результаты плей-офф", "", ""},
    {"Карты матча", "ID матча", "2400791"},
    {"Путь команды", "Название команды", "THE ONE"},
    {"Процент побед на картах", "", ""},
    {"Популярность карт", "Минимум игр", "2"},
    {"Самая длинная карта по раундам", "", ""},
    {"Статистика по стадиям", "", ""},
    {"Команды с положительной разницей раундов", "", ""},
    {"Лидеры каждой карты по разнице раундов", "", ""},
    {"Итог финала", "", ""}
};

string readSQL(const string& name) {
    string path = "sql/" + name + ".sql";
    ifstream in(path);
    if (!in) throw runtime_error("Не удалось открыть " + path);
    ostringstream contents;
    contents << in.rdbuf();
    return contents.str();
}

void initialize(PGconn* db) {
    string script = "BEGIN; SET LOCAL client_min_messages=warning;\n" +
                    readSQL("schema") + "\n" + readSQL("data") + "\nCOMMIT;";
    Result result(PQexec(db, script.c_str()), PQclear);
    if (PQresultStatus(result.get()) != PGRES_COMMAND_OK)
        throw runtime_error(PQerrorMessage(db));
}

int number(const string& text) {
    int value = 0;
    const char* end = text.data() + text.size();
    auto parsed = from_chars(text.data(), end, value);
    return parsed.ec == errc{} && parsed.ptr == end ? value : -1;
}

string trim(const string& text) {
    auto first = text.find_first_not_of(" \t\r");
    if (first == string::npos) return "";
    return text.substr(first, text.find_last_not_of(" \t\r") - first + 1);
}

void report(PGconn* db, int n, const string& value) {
    if ((n == 2 || n == 5) && number(value) < 1) {
        cout << "Введите положительное целое число\n";
        return;
    }
    string sql = readSQL((n < 10 ? "0" : "") + to_string(n));
    const char* param = value.c_str();
    int count = menu[n-1].prompt.empty() ? 0 : 1;
    Result result(PQexecParams(db, sql.c_str(), count, nullptr, &param,
                               nullptr, nullptr, 0), PQclear);
    PGresult* rows = result.get();
    if (PQresultStatus(rows) != PGRES_TUPLES_OK)
        throw runtime_error(PQerrorMessage(db));
    if (!PQntuples(rows)) {
        cout << "Нет данных\n";
        return;
    }
    for (int i = -1; i < PQntuples(rows); ++i) {
        for (int j = 0; j < PQnfields(rows); ++j) {
            if (j) cout << " | ";
            if (i == -1) cout << PQfname(rows, j);
            else cout << (PQgetisnull(rows, i, j) ? "—" : PQgetvalue(rows, i, j));
        }
        cout << '\n';
    }
}

int main() try {
    const char* url = getenv("DATABASE_URL");
    Connection db(PQconnectdb(url && *url ? url :
        "host=/var/run/postgresql dbname=laba6 sslmode=disable"), PQfinish);
    if (!db || PQstatus(db.get()) != CONNECTION_OK)
        throw runtime_error(db ? PQerrorMessage(db.get()) : "Ошибка подключения");
    initialize(db.get());
    string line;
    while (true) {
        cout << "\nPGL Major Singapore 2026 — плей-офф\n";
        for (size_t i = 0; i < menu.size(); ++i)
            cout << i+1 << ". " << menu[i].title << '\n';
        cout << "0. Выход\nВыбор: ";
        if (!getline(cin, line)) break;
        int n = number(trim(line));
        if (n == 0) break;
        if (n < 1 || n > static_cast<int>(menu.size())) {
            cout << "Введите число от 0 до 10\n";
            continue;
        }
        const Report& item = menu[n-1];
        string value = item.fallback;
        if (!item.prompt.empty()) {
            cout << item.prompt << " [Enter — " << value << "]: ";
            if (!getline(cin, line)) break;
            if (!trim(line).empty()) value = trim(line);
        }
        report(db.get(), n, value);
    }
} catch (const exception& e) {
    cerr << e.what() << '\n';
    return 1;
}
