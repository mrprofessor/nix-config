// Cmd-W: ask before closing the focused tab. Enter confirms, Esc cancels.
import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { run, props, closeOverlay, theme, focused, spaces } from "herdr";

export default class CloseTab extends View {
  init(_props, cx) {
    // Pin the tab now, so focus moving later can't change the victim.
    const f = focused();
    this.tabId = f?.tab ?? null;
    const tab = spaces().flatMap((s) => s.tabs).find((t) => t.id === this.tabId);
    this.label = tab ? (tab.named ? `"${tab.name}"` : `tab ${tab.name}`) : "this tab";
    this.panes = tab?.panes ?? 0;
    this.handle = cx.focus_handle();
    this.handle.focus();
  }

  cancel() {
    closeOverlay(props().overlay);
  }

  yes() {
    closeOverlay(props().overlay);
    if (this.tabId) run("tab.close", { id: this.tabId });
  }

  render() {
    const t = theme();
    const detail = this.panes > 1 ? `Its ${this.panes} panes and their terminals will end.` : "Its terminal will end.";
    const button = (id, label, bg, fg, onClick) =>
      h_flex().id(id).h(32).px(14).items_center().rounded(8).border_1().border_color(id === "no" ? t.input : bg).bg(bg).text_color(fg).cursor_pointer().hover((s) => s.opacity(0.88)).on_click(onClick).child(label);
    return v_flex()
      .id("close-tab")
      .track_focus(this.handle)
      .on_key_down((e, cx) => {
        if (e.key === "enter") this.yes();
        else if (e.key === "escape") this.cancel();
        else return;
        cx.stop_propagation();
      })
      .size_full().min_h(0).p(18).gap(12).rounded(8).bg(t.popover).text_size(13)
      .child(h_flex().items_center()
        .child(div().flex_1().text_size(15).font_semibold().text_color(t.foreground).child(`Close ${this.label}?`))
        .child(div().text_size(11).text_color(t.dim).child("Esc")))
      .child(div().flex_1().min_h(0).text_color(t.muted).child(detail))
      .child(h_flex().justify_end().gap(8).text_size(12)
        .child(button("no", "Cancel", t.raised, t.foreground, () => this.cancel()))
        .child(button("yes", "Close", t.solid, t.solid_foreground, () => this.yes())));
  }
}
