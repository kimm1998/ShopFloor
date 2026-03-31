page 50104 "Shop Floor Employee Group Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "Shop Floor Employee Group";
    Caption = 'Shop Floor Employee Group';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the code for the employee group.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the employee group.';
                }
                field("Supervisor No."; Rec."Supervisor No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the supervisor for this employee group.';
                }

                field("Routing Filter"; Rec."Dispatch Filter")
                {
                    ApplicationArea = all;
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        EditFilter;
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {

            action(Visibility)
            {
                ApplicationArea = All;
                Caption = 'Production Order Visibility';
                Image = Filter;
                RunObject = Page "Prod. Order Visibility List";
                RunPageLink = "Group Code" = field("Code");
                ToolTip = 'Manage which production orders this group can access.';
            }
        }
    }
    Local procedure EditFilter()
    var
        FilterPageBuilder: FilterPageBuilder;
        RequisitionLine: Record "Requisition Line";
    begin
        FilterPageBuilder.AddTable('Prod. Order Routing Line', 5409);
        FilterPageBuilder.PageCaption := 'Prod. Order Routing Line' + ' Filter';
        if rec."Dispatch Filter" <> '' then
            FilterPageBuilder.SetView('Prod. Order Routing Line', rec."Dispatch Filter");
        if FilterPageBuilder.RunModal() then
            rec."Dispatch Filter" := FilterPageBuilder.GetView('Prod. Order Routing Line');
        rec.Modify(false);
    end;

}