// Queries of OuterFilterMissingRowMatrix.al. Each comment names the shape: the filtered data item, then what surrounds it.

// Child left, its link field SId not used; side linked to the child's Id. No filter.
query 52126 "LT OF M Link Missing"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = CId = DC.Id; SqlJoinType = LeftOuterJoin; column(S; Id) { } } } } }
}

// DataItemTableFilter on the root of a right join, Code field.
query 52127 "LT OF M TF Root Code"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { DataItemTableFilter = PC = const(''); column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

// DataItemTableFilter on the root of a right join, Text field.
query 52128 "LT OF M TF Root Text"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { DataItemTableFilter = PT = const(''); column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

// DataItemTableFilter on the middle item; a later right join makes the middle item missing.
query 52129 "LT OF M TF Middle"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DS; "LT OF Side") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; DataItemTableFilter = C = const(''); column(S; Id) { }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } } }
}

// DataItemTableFilter on the child, then a right join.
query 52130 "LT OF M TF Then Right"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; DataItemTableFilter = C = const(''); column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(S; Id) { } } } } }
}

// Column element with a ColumnFilter on the root of a right join.
query 52131 "LT OF M Root Column"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } column(F; PC) { ColumnFilter = F = const(''); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52132 "LT OF M Root Text"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PT) { ColumnFilter = F = const(''); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52133 "LT OF M Root Integer"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PI) { ColumnFilter = F = const(0); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52134 "LT OF M Root Boolean"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PB) { ColumnFilter = F = const(false); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52135 "LT OF M Root Option"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PO) { ColumnFilter = F = const(" "); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52136 "LT OF M Root Enum"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PE) { ColumnFilter = F = const(" "); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52137 "LT OF M Root Text Full"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PT) { ColumnFilter = F = const(''); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = FullOuterJoin; column(C; Id) { } } } }
}

// Filter element on the middle item; a later right join makes the middle item missing.
query 52138 "LT OF M Middle"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DS; "LT OF Side") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(S; Id) { }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } } }
}

// Run-time filters on the root of a right join.
query 52139 "LT OF M Root Run"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PC) { }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

// Run-time filters on the child of a left join.
query 52140 "LT OF M Child Run"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { } column(C; Id) { } } } }
}

// Filtered child, then a second left join.
query 52141 "LT OF M Then Left"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; column(S; Id) { } } } } }
}

query 52142 "LT OF M Then Inner"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = ParentNo = DP.No; SqlJoinType = InnerJoin; column(S; Id) { } } } } }
}

query 52143 "LT OF M Then Cross"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DK; "LT OF Cross") { SqlJoinType = CrossJoin; column(S; No) { } } } } }
}

query 52144 "LT OF M Then Right"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(S; Id) { } } } } }
}

query 52145 "LT OF M Then Full"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = ParentNo = DP.No; SqlJoinType = FullOuterJoin; column(S; Id) { } } } } }
}

// Right join first, then the filtered child below it.
query 52146 "LT OF M Right Before"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DS; "LT OF Side") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(S; Id) { }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin;
        filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { } } } } }
}

query 52147 "LT OF M Link Filt Left"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = CId = DC.Id; SqlJoinType = LeftOuterJoin; column(S; Id) { } } } } }
}

query 52148 "LT OF M Link Filt Inner"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { }
        dataitem(DS; "LT OF Side") { DataItemLink = CId = DC.Id; SqlJoinType = InnerJoin; column(S; Id) { } } } } }
}

// Side first; the filtered child is linked to the side.
query 52149 "LT OF M Filt From Side"
{
    OrderBy = ascending(P, C, S);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DS; "LT OF Side") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; column(S; Id) { }
        dataitem(DC; "LT OF Child") { DataItemLink = SId = DS.Id; SqlJoinType = LeftOuterJoin;
        filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { } } } } }
}

query 52150 "LT OF M Group Count"
{
    OrderBy = ascending(P);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); }
        column(N) { Method = Count; } } } }
}

query 52151 "LT OF M Group Zero"
{
    OrderBy = ascending(P);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); }
        column(N) { Method = Count; ColumnFilter = N = const(0); } } } }
}

query 52152 "LT OF M Group Right"
{
    OrderBy = ascending(P);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PC) { ColumnFilter = F = const(''); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin;
        column(N) { Method = Count; } } } }
}

query 52153 "LT OF M Top Desc"
{
    TopNumberOfRows = 2;
    OrderBy = descending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { } } } }
}

query 52154 "LT OF M Top Right"
{
    TopNumberOfRows = 2;
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PC) { ColumnFilter = F = const(''); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52155 "LT OF M Order Desc"
{
    OrderBy = descending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { } } } }
}

// Static root filter on a right join: used for SetRange without a value, run-time TopNumberOfRows and SaveAs.
query 52156 "LT OF M Right Static"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } filter(F; PC) { ColumnFilter = F = const(''); }
        dataitem(DC; "LT OF Child") { DataItemLink = ParentNo = DP.No; SqlJoinType = RightOuterJoin; column(C; Id) { } } } }
}

query 52157 "LT OF M Static Blank"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const(''); } column(C; Id) { } } } }
}

query 52158 "LT OF M Static X"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; filter(F; C) { ColumnFilter = F = const('X'); } column(C; Id) { } } } }
}

query 52159 "LT OF M Static X Col"
{
    OrderBy = ascending(P, C);
    elements { dataitem(DP; "LT OF Parent") { column(P; No) { } dataitem(DC; "LT OF Child") {
        DataItemLink = ParentNo = DP.No; SqlJoinType = LeftOuterJoin; column(F; C) { ColumnFilter = F = const('X'); } column(C; Id) { } } } }
}
