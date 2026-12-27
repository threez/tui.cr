require "../spec_helper"

private class StubDetailSource < TUI::DetailDataSource
  def title(id : String) : String
    "Detail: #{id}"
  end

  def lines(id : String, expansions : Set(Symbol)) : Array(TUI::DetailLine)
    [TUI::DetailLine.new("Name", id)]
  end

  def toggles : Array(Symbol)
    [:rdeps, :shlib_users]
  end

  def toggle_label(sym : Symbol) : String
    case sym
    when :rdeps       then "dependents"
    when :shlib_users then "lib users"
    else                   sym.to_s
    end
  end
end

private class LongDetailSource < StubDetailSource
  def lines(id : String, expansions : Set(Symbol)) : Array(TUI::DetailLine)
    [TUI::DetailLine.new("Text", ("a".."z").join), TUI::DetailLine.new("Last", "end")]
  end
end

private def render(view, width, height, scroller) : Array(String)
  buffer = TUI::Buffer.new(width, height)
  view.render_content(buffer, TUI::ScrollControl.new(scroller, height))
  (0...height).map { |row| (0...width).map { |col| buffer.cell(row, col).char }.join.rstrip }
end

private def scroll(visible = 15)
  TUI::ScrollControl.new(TUI::Scroller.new, visible)
end

describe TUI::DetailView do
  describe "toggle key assignment" do
    it "assigns 'a' to the first toggle and 'b' to the second, in source.toggles order" do
      view = TUI::DetailView.new(StubDetailSource.new)
      view.load("pkg")

      view.handle_key(TUI::KeyEvent.new(TUI::Key::Char, 'a'), scroll).should be_true
      view.handle_key(TUI::KeyEvent.new(TUI::Key::Char, 'b'), scroll).should be_true
    end

    it "does not respond to 'r' or 'l' — the old hardcoded hint text was wrong" do
      view = TUI::DetailView.new(StubDetailSource.new)
      view.load("pkg")

      view.handle_key(TUI::KeyEvent.new(TUI::Key::Char, 'r'), scroll).should be_false
      view.handle_key(TUI::KeyEvent.new(TUI::Key::Char, 'l'), scroll).should be_false
    end
  end

  describe "#status_hint" do
    it "pairs each real toggle letter with its actual label, matching dispatch exactly" do
      view = TUI::DetailView.new(StubDetailSource.new)
      view.load("pkg")

      view.status_hint.should eq(" ↑↓/PgUp/PgDn:scroll a:dependents  b:lib users  Esc:back")
    end
  end

  describe "scroll keys" do
    it "still handles Up/Down/PageUp/PageDown/wheel unaffected by the toggle menu" do
      view = TUI::DetailView.new(StubDetailSource.new)
      view.load("pkg")

      view.handle_key(TUI::KeyEvent.new(TUI::Key::Up), scroll).should be_true
      view.handle_key(TUI::KeyEvent.new(TUI::Key::Down), scroll).should be_true
      view.handle_key(TUI::KeyEvent.new(TUI::Key::PageUp), scroll).should be_true
      view.handle_key(TUI::KeyEvent.new(TUI::Key::PageDown), scroll).should be_true
      view.handle_key(TUI::KeyEvent.new(TUI::Key::MouseWheelUp), scroll).should be_true
      view.handle_key(TUI::KeyEvent.new(TUI::Key::MouseWheelDown), scroll).should be_true
    end
  end

  it "scrolls through the rows of a wrapped value to the last line" do
    view = TUI::DetailView.new(LongDetailSource.new, label_width: 4)
    view.load("pkg")
    scroller = TUI::Scroller.new
    render(view, 12, 3, scroller).should eq([" Text abcde\\", "      fghij\\", "      klmno\\"])
    view.content_size.should eq(7)

    view.handle_key(TUI::KeyEvent.new(TUI::Key::Down), TUI::ScrollControl.new(scroller, 3))
    render(view, 12, 3, scroller).first.should eq("      fghij\\")
    20.times { view.handle_key(TUI::KeyEvent.new(TUI::Key::Down), TUI::ScrollControl.new(scroller, 3)) }
    render(view, 12, 3, scroller).should eq(["      uvwxy\\", "      z", " Last end"])
  end

  it "renders when there is no room for the value column" do
    view = TUI::DetailView.new(LongDetailSource.new)
    view.load("pkg")
    {0, 5, 18, 19, 20}.each { |width| render(view, width, 3, TUI::Scroller.new) }
  end
end
