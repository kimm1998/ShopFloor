page 50140 "Quality Test Assignment List"
{
    PageType = list;
    ApplicationArea = All;
    UsageCategory = Administration;
    CardPageId = "Quality Test Assignment Card";
    Editable = false;
    SourceTable = "Quality Test Assignment";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the number of the item, item category, work center, or operation.';
                }
                field("Work Center"; Rec."Work Center Filter")
                {
                    ToolTip = 'Specifies the value of the Work Center field.', Comment = '%';
                }

                field("Item No"; Rec."Item Filter")
                {
                    ToolTip = 'Specifies the value of the Item No field.', Comment = '%';
                }
                field(Model; Rec."Model Filter")
                {
                    ToolTip = 'Specifies the value of the Model field.', Comment = '%';
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ToolTip = 'Specifies whether this assignment is for an Item, Item Category, Work Center, or Operation.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {

                trigger OnAction()
                begin

                end;
            }
        }
    }

    var
        myInt: Integer;
}