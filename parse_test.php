<?php
$dom = new DOMDocument();
@$dom->loadHTMLFile('napanta_test.html');
$xpath = new DOMXPath($dom);
// Finding the table rows. The table has columns: Commodity, AMC Market, Variety, Min, Max, Avg, Date.
// Let's print out all rows of tables.
$rows = $xpath->query('//table//tr');
echo "Found " . $rows->length . " rows.\n";
foreach($rows as $r) {
    $cols = $xpath->query('td', $r);
    if($cols->length > 0) {
        $row_data = [];
        foreach($cols as $c) {
            $row_data[] = trim($c->nodeValue);
        }
        echo implode(" | ", $row_data) . "\n";
    }
}
