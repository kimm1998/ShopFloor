page 50130 "Production Role Center"
{
    PageType = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {

        }
    }

    actions
    {
        area(Embedding)
        {
            action(DispatchList)
            {
                ApplicationArea = All;
                Caption = 'Dispatch List';
                Image = List;
                RunObject = Page "Dispatch List";
                ToolTip = 'View your assigned production orders.';
            }
        }
    }
}