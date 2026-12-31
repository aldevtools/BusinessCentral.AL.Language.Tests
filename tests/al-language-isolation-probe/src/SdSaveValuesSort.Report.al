namespace ALLanguage.IsolationProbe;

// Reports of "LT SD SVR Sort Tests" (V3, V4, V5, V8). Each data item logs the request page variable,
// its filter, sort key and direction.
report 57901 "LT SD SVR Sort V3"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR Sort Log";
        V: Text;
}

report 57891 "LT SD SVR Sort V4"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR Sort Log";
        V: Text;
}

report 57892 "LT SD SVR Sort V5"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
        dataitem(Item2; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + Item2.GetFilter(Name) + '|' + Item2.CurrentKey() + '|' + Format(Item2.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR Sort Log";
        V: Text;
}

report 57895 "LT SD SVR Sort V8"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR Sort Log";
        V: Text;
}
