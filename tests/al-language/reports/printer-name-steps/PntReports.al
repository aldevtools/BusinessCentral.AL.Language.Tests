report 60150 "PNT One"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            column(N; No) { }
            trigger OnPreDataItem() begin L.Add('A<'); end;
            trigger OnAfterGetRecord() begin L.Add('A'); end;
            trigger OnPostDataItem() begin L.Add('A>'); end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}

report 60151 "PNT Word"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord() begin L.Add('A'); end;
        }
    }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}

report 60152 "PNT Two"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            column(N; No) { }
            trigger OnPreDataItem() begin L.Add('A<'); end;
            trigger OnAfterGetRecord() begin L.Add('A'); end;
            trigger OnPostDataItem() begin L.Add('A>'); end;
        }
        dataitem(B; "PNT Row2")
        {
            column(M; No) { }
            trigger OnPreDataItem() begin L.Add('B<'); end;
            trigger OnAfterGetRecord() begin L.Add('B'); end;
            trigger OnPostDataItem() begin L.Add('B>'); end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntTwoL.rdlc'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}

report 60153 "PNT Detail"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            PrintOnlyIfDetail = true;
            column(N; No) { }
            dataitem(B; "PNT Row2")
            {
                column(M; No) { }
                trigger OnPreDataItem() begin L.Add('B<'); end;
                trigger OnAfterGetRecord() begin L.Add('B'); end;
                trigger OnPostDataItem() begin L.Add('B>'); end;
            }
            trigger OnPreDataItem() begin L.Add('A<'); end;
            trigger OnAfterGetRecord() begin L.Add('A'); end;
            trigger OnPostDataItem() begin L.Add('A>'); end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntDetailL.rdlc'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}

report 60154 "PNT Detail Alone"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            PrintOnlyIfDetail = true;
            column(N; No) { }
            trigger OnPreDataItem() begin L.Add('A<'); end;
            trigger OnAfterGetRecord() begin L.Add('A'); end;
            trigger OnPostDataItem() begin L.Add('A>'); end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntDetailAloneL.rdlc'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}

report 60155 "PNT Detail Off"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            column(N; No) { }
            dataitem(B; "PNT Row2")
            {
                column(M; No) { }
                trigger OnPreDataItem() begin L.Add('B<'); end;
                trigger OnAfterGetRecord() begin L.Add('B'); end;
                trigger OnPostDataItem() begin L.Add('B>'); end;
            }
            trigger OnPreDataItem() begin L.Add('A<'); end;
            trigger OnAfterGetRecord() begin L.Add('A'); end;
            trigger OnPostDataItem() begin L.Add('A>'); end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntDetailOffL.rdlc'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}
