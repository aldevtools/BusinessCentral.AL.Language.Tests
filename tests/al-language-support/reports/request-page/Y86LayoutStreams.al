report 94587 "LT Y86 Rdlc Report"
{
    UsageCategory = None;
    DefaultRenderingLayout = Y86Rdlc;

    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }

    rendering
    {
        layout(Y86Rdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/request-page/Y86Layout.rdlc';
            Caption = 'Y86 RDLC layout';
        }
    }
}
