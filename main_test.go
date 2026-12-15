package main

import (
	"strings"
	"testing"
)

func TestReports(t *testing.T) {
	db, err := connect()
	if err != nil {
		t.Fatal(err)
	}
	defer db.Close()
	for i := 0; i < 2; i++ {
		if err := initialize(db); err != nil {
			t.Fatal(err)
		}
	}
	for _, tc := range []struct {
		n        int
		value    string
		rows     int
		contains string
	}{
		{1, "", 7, "THE ONE|2:0|Vitality"},
		{2, "2400791", 2, "Cache|THE ONE|13:11|Vitality|THE ONE"},
		{2, "2400791", 2, "Inferno|THE ONE|13:7"},
		{2, "1", 0, ""},
		{3, "the one", 2, "Полуфинал|FURIA|0:2"},
		{3, "Unknown", 0, ""},
		{4, "", 8, "THE ONE|4|2|50.0"},
		{5, "2", 5, "Dust II|5"},
		{5, "6", 0, ""},
		{6, "", 1, "Dust II|FURIA|16:14|Spirit|30"},
		{7, "", 3, "Четвертьфинал|4|9"},
		{8, "", -1, "FURIA"},
		{9, "", -1, "Cache"},
		{10, "", 1, "FURIA|3:1|Natus Vincere"},
	} {
		data, err := query(db, tc.n, tc.value)
		if err != nil {
			t.Fatal(err)
		}
		var lines []string
		for _, row := range data[1:] {
			lines = append(lines, strings.Join(row, "|"))
		}
		if (tc.rows >= 0 && len(lines) != tc.rows) || !strings.Contains(strings.Join(lines, "\n"), tc.contains) {
			t.Errorf("Запрос %d: %v", tc.n, lines)
		}
	}
	for _, n := range []int{2, 5} {
		if _, err := query(db, n, "-1"); err == nil {
			t.Error("Принято отрицательное число")
		}
	}
}
