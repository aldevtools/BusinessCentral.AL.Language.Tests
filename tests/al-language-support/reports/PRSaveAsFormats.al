report 69547 "PR Save Report"
{
    ProcessingOnly = false;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Row; "PR Oid Row")
        {
            column(IdCol; Id) { }
        }
    }
}
