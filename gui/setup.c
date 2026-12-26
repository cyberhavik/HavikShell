// SPDX-License-Identifier: MIT
#include <gtk/gtk.h>
#include <vte/vte.h>
#include <sys/wait.h>
#include <unistd.h>

static GtkWidget *win, *stack, *next, *back, *remove_button, *terminal, *review;
static GtkWidget *options[3], *settings[4], *shells[3], *status, *steps;
static char *base, *installer, *uninstaller;
static const char *modes[] = {"default", "custom", "developer"};
static int page, mode;
static gboolean removing, busy, managed;
static char *plan[12];

static GtkWidget *box(GtkWidget *parent, gboolean horizontal, int gap) {
    GtkWidget *b = gtk_box_new(horizontal ? GTK_ORIENTATION_HORIZONTAL : GTK_ORIENTATION_VERTICAL, gap);
    if (parent) gtk_box_pack_start(GTK_BOX(parent), b, FALSE, FALSE, 0);
    return b;
}
static GtkWidget *label(GtkWidget *parent, const char *text, const char *name) {
    GtkWidget *l = gtk_label_new(text);
    gtk_widget_set_name(l, name);
    gtk_label_set_xalign(GTK_LABEL(l), 0);
    gtk_label_set_line_wrap(GTK_LABEL(l), TRUE);
    gtk_box_pack_start(GTK_BOX(parent), l, FALSE, FALSE, 0);
    return l;
}
static void button_text(const char *text) {
    gtk_button_set_label(GTK_BUTTON(next), text);
}
static void show_page(int index) {
    const char *names[] = {"choose","configure","review","progress"};
    const char *titles[] = {"1 of 3","1 of 3","2 of 3","3 of 3"};
    page = index;
    gtk_stack_set_visible_child_name(GTK_STACK(stack), names[index]);
    gtk_label_set_text(GTK_LABEL(steps), titles[index]);
    gtk_widget_set_visible(remove_button, managed && !index);
    gtk_widget_set_visible(back, index != 3);
    gtk_button_set_label(GTK_BUTTON(back), index ? "Back" : "Cancel");
    gtk_widget_set_sensitive(next, index != 3);
    if (index == 0 || index == 1) button_text("Continue  →");
    if (index == 2) button_text(removing ? "Remove setup" : "Install");
    if (index == 3) button_text("Working…");
    gtk_widget_grab_focus(index == 3 ? terminal : next);
}
static GtkWidget *make_page(const char *name) {
    GtkWidget *b = box(NULL, FALSE, 10);
    gtk_stack_add_named(GTK_STACK(stack), b, name);
    return b;
}
static void message(const char *text) {
    GtkWidget *d = gtk_message_dialog_new(GTK_WINDOW(win), GTK_DIALOG_MODAL,
        GTK_MESSAGE_INFO, GTK_BUTTONS_CLOSE, "%s", text);
    gtk_dialog_run(GTK_DIALOG(d));
    gtk_widget_destroy(d);
}
static void prepare(void) {
    if (removing) {
        gtk_label_set_text(GTK_LABEL(review),
            "Remove HavikShell from this account?\n\nThis removes the startup hooks and font link, restores saved Ptyxis preferences and archives the managed files.\n\nSystem packages, backups and this desktop installer will stay installed.");
        show_page(2);
        return;
    }
    plan[0] = "bash"; plan[1] = installer; plan[2] = "--gui";
    plan[3] = (char *)modes[mode];
    static char *const shell_ids[] = {"both","bash","zsh"};
    for (int i=0;i<3;i++)
        if (gtk_toggle_button_get_active(GTK_TOGGLE_BUTTON(shells[i])))
            plan[4]=shell_ids[i];
    for (int i=0; i<4; i++)
        plan[5+i] = gtk_toggle_button_get_active(GTK_TOGGLE_BUTTON(settings[i])) ? "yes" : "no";
    plan[9] = "--dry-run";
    char *output = NULL, *err = NULL;
    int code = 0;
    GError *error = NULL;
    gboolean ok = g_spawn_sync(base, plan, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL,
                               &output, &err, &code, &error);
    plan[9] = NULL;
    if (!ok || code != 0) message(error ? error->message : err);
    else {
        gtk_label_set_text(GTK_LABEL(review), g_strstrip(output));
        show_page(2);
    }
    g_clear_error(&error);
    g_free(output); g_free(err);
}
static void finish(gboolean ok, const char *reason) {
    busy = FALSE;
    gtk_widget_set_sensitive(next, TRUE);
    gtk_widget_set_visible(back, !ok);
    gtk_button_set_label(GTK_BUTTON(back), "Back");
    button_text("Close");
    gtk_label_set_text(GTK_LABEL(status), ok ?
        (removing ? "Setup removed. Open a fresh terminal." :
         "Setup complete. Open a new terminal and type havikshell.") : reason);
}
static void exited(VteTerminal *term, gint code, gpointer data) {
    if (busy) finish(WIFEXITED(code) && WEXITSTATUS(code)==0,
        "Setup stopped. Check the output below before trying again.");
}
static void spawned(VteTerminal *term, GPid pid, GError *error, gpointer data) {
    if (error) finish(FALSE, error->message);
}
static void run(void) {
    char *undo[] = {"bash",uninstaller,NULL};
    busy = TRUE;
    show_page(3);
    gtk_label_set_text(GTK_LABEL(status), "Answer any prompts below. Passwords stay hidden while you type.");
    vte_terminal_reset(VTE_TERMINAL(terminal), TRUE, TRUE);
    vte_terminal_spawn_async(VTE_TERMINAL(terminal), VTE_PTY_DEFAULT, base,
        removing ? undo : plan, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL,
        -1, NULL, spawned, NULL);
}
static void advance(GtkButton *b, gpointer data) {
    if (busy) return;
    switch (page) {
    case 0:
        removing = GTK_WIDGET(b) == remove_button;
        for (int i=0; i<3; i++)
            if (gtk_toggle_button_get_active(GTK_TOGGLE_BUTTON(options[i]))) mode=i;
        if (!removing && mode==1) show_page(1); else prepare();
        break;
    case 1: prepare(); break;
    case 2: run(); break;
    case 3: gtk_widget_destroy(win); break;
    }
}
static void previous(GtkButton *button, gpointer data) {
    if (busy) return;
    if (page==0) gtk_widget_destroy(win);
    else show_page(page==2 && mode==1 && !removing ? 1 : 0);
}
static gboolean close_window(GtkWidget *widget, GdkEvent *event, gpointer data) {
    if (busy) message("Setup is running. Wait for it to finish or answer the prompt in the terminal.");
    return busy;
}
static void package_toggle(GtkToggleButton *button, gpointer data) {
    gboolean enabled=gtk_toggle_button_get_active(button);
    gtk_widget_set_sensitive(settings[3], enabled);
    if (!enabled) gtk_toggle_button_set_active(GTK_TOGGLE_BUTTON(settings[3]), FALSE);
}
static GtkWidget *button(GtkWidget *parent, const char *text, GCallback cb) {
    GtkWidget *b = gtk_button_new_with_label(text);
    gtk_box_pack_start(GTK_BOX(parent), b, FALSE, FALSE, 0);
    g_signal_connect(b, "clicked", cb, NULL);
    return b;
}
static GtkWidget *scroll(GtkWidget *parent, GtkWidget *child) {
    GtkWidget *s = gtk_scrolled_window_new(NULL,NULL);
    gtk_scrolled_window_set_policy(GTK_SCROLLED_WINDOW(s), GTK_POLICY_NEVER, GTK_POLICY_AUTOMATIC);
    gtk_container_add(GTK_CONTAINER(s),child);
    gtk_box_pack_start(GTK_BOX(parent),s,TRUE,TRUE,0);
    return s;
}
static void line(cairo_t *cr, double x, double y, double u, double v) {
    cairo_move_to(cr,x,y); cairo_line_to(cr,u,v); cairo_stroke(cr);
}
static void dot(cairo_t *cr, double x, double y, double radius) {
    cairo_arc(cr,x,y,radius,0,2*G_PI); cairo_fill(cr);
}
static gboolean illustration(GtkWidget *w, cairo_t *cr, gpointer data) {
    cairo_translate(cr,gtk_widget_get_allocated_width(w)/2.-126,0);
    cairo_set_line_cap(cr,CAIRO_LINE_CAP_ROUND);
    cairo_set_line_join(cr,CAIRO_LINE_JOIN_ROUND);
    cairo_set_line_width(cr,2);
    cairo_set_source_rgb(cr,.46,.77,1);
    for (int i=0;i<4;i++) {
        double x[]={13,33,221,240}, y[]={23,55,13,46};
        line(cr,x[i]-3,y[i],x[i]+3,y[i]); line(cr,x[i],y[i]-3,x[i],y[i]+3);
    }
    dot(cr,31,10,1.5); dot(cr,217,57,1.5);
    cairo_set_line_width(cr,3);
    line(cr,115,34,142,34); line(cr,135,27,142,34); line(cr,135,41,142,34);
    cairo_set_source_rgb(cr,.23,.56,.99);
    cairo_rectangle(cr,52,17,46,34);
    cairo_set_line_width(cr,18); cairo_stroke(cr);
    cairo_set_source_rgb(cr,.07,.12,.21);
    cairo_rectangle(cr,51,27,48,25);
    cairo_set_line_width(cr,12); cairo_fill_preserve(cr); cairo_stroke(cr);
    cairo_rectangle(cr,45,21,60,18); cairo_fill(cr);
    cairo_set_source_rgb(cr,.85,.94,1);
    for (int i=0;i<3;i++) dot(cr,52+6*i,15,1.55);
    cairo_set_line_width(cr,3);
    line(cr,60,32,68,39); line(cr,68,39,60,46); line(cr,75,46,86,46);
    if (data) {
        gdk_cairo_set_source_pixbuf(cr,GDK_PIXBUF(data),153,2);
        cairo_paint(cr);
    }
    return FALSE;
}
static gboolean glyph(GtkWidget *w, cairo_t *cr, gpointer data) {
    int i=GPOINTER_TO_INT(data);
    cairo_translate(cr,gtk_widget_get_allocated_width(w)/2.,gtk_widget_get_allocated_height(w)/2.);
    cairo_set_line_width(cr,1.9);
    cairo_set_line_cap(cr,CAIRO_LINE_CAP_ROUND);
    cairo_set_line_join(cr,CAIRO_LINE_JOIN_ROUND);
    if (i==0) {
        cairo_set_source_rgb(cr,.48,.78,1);
        cairo_move_to(cr,0,-10); cairo_line_to(cr,10,-5); cairo_line_to(cr,0,0);
        cairo_line_to(cr,-10,-5); cairo_close_path(cr); cairo_stroke(cr);
        for(int y=0;y<=5;y+=5) { line(cr,-10,y,0,y+5); line(cr,0,y+5,10,y); }
    } else if(i==1) {
        cairo_set_source_rgb(cr,.71,.63,1);
        for(int j=-1;j<=1;j++) {
            int x=j ? -4*j : 2;
            line(cr,-9,j*7,x-3,j*7); line(cr,x+3,j*7,9,j*7);
            cairo_arc(cr,x,j*7,2.3,0,2*G_PI); cairo_stroke(cr);
        }
    } else {
        cairo_set_source_rgb(cr,.39,.86,.74);
        line(cr,-6,-5,-11,0); line(cr,-11,0,-6,5);
        line(cr,6,-5,11,0); line(cr,11,0,6,5); line(cr,2,-9,-2,9);
    }
    return FALSE;
}
#define REPO "https://github.com/cyberhavik/HavikShell"
static GdkPixbuf *brand_icon;
static GtkWidget *center_text(GtkWidget *,const char *,const char *);

static void info_link(GtkButton *button, gpointer uri) {
    GError *error=NULL;
    GtkWindow *dialog=GTK_WINDOW(gtk_widget_get_toplevel(GTK_WIDGET(button)));
    if (!gtk_show_uri_on_window(dialog,uri,GDK_CURRENT_TIME,&error)) {
        GtkWidget *notice=gtk_message_dialog_new(dialog,GTK_DIALOG_MODAL,GTK_MESSAGE_INFO,
            GTK_BUTTONS_CLOSE,"Open this address in your browser\n\n%s",(char *)uri);
        gtk_message_dialog_format_secondary_text(GTK_MESSAGE_DIALOG(notice),"%s",error->message);
        gtk_dialog_run(GTK_DIALOG(notice));
        gtk_widget_destroy(notice);
        g_error_free(error);
    }
}
static void disclosure(GtkToggleButton *button,gpointer arrow) {
    gtk_label_set_text(GTK_LABEL(arrow),gtk_toggle_button_get_active(button) ? "⌄" : "›");
}
static void info_row(GtkWidget *parent,const char *title,const char *description,const char *uri) {
    GtkWidget *row=uri ? gtk_button_new() : gtk_toggle_button_new();
    gtk_widget_set_name(row,"info-row");
    GtkWidget *linebox=box(NULL,TRUE,10);
    GtkWidget *name=label(linebox,title,"info-name");
    gtk_box_set_child_packing(GTK_BOX(linebox),name,TRUE,TRUE,0,GTK_PACK_START);
    gtk_container_add(GTK_CONTAINER(row),linebox);
    gtk_box_pack_start(GTK_BOX(parent),row,FALSE,FALSE,0);
    atk_object_set_name(gtk_widget_get_accessible(row),title);
    if (uri) {
        label(linebox,"↗","arrow");
        gtk_widget_set_tooltip_text(row,uri);
        g_signal_connect(row,"clicked",G_CALLBACK(info_link),(gpointer)uri);
    } else {
        GtkWidget *arrow=label(linebox,"›","arrow");
        GtkWidget *panel=gtk_revealer_new();
        gtk_box_pack_start(GTK_BOX(parent),panel,FALSE,FALSE,0);
        GtkWidget *text=gtk_label_new(description);
        gtk_label_set_line_wrap(GTK_LABEL(text),TRUE);
        gtk_label_set_max_width_chars(GTK_LABEL(text),40);
        gtk_label_set_xalign(GTK_LABEL(text),0);
        gtk_label_set_selectable(GTK_LABEL(text),TRUE);
        gtk_widget_set_name(text,"details");
        gtk_container_add(GTK_CONTAINER(panel),text);
        g_object_bind_property(row,"active",panel,"reveal-child",G_BINDING_SYNC_CREATE);
        g_signal_connect(row,"toggled",G_CALLBACK(disclosure),arrow);
    }
}
static void about(GtkButton *button, gpointer data) {
    GtkWidget *dialog=gtk_dialog_new_with_buttons("About HavikShell",GTK_WINDOW(win),
        GTK_DIALOG_MODAL|GTK_DIALOG_DESTROY_WITH_PARENT|GTK_DIALOG_USE_HEADER_BAR,NULL,NULL);
    gtk_window_set_default_size(GTK_WINDOW(dialog),380,490);
    gtk_window_set_position(GTK_WINDOW(dialog),GTK_WIN_POS_CENTER_ON_PARENT);
    gtk_window_set_icon(GTK_WINDOW(dialog),brand_icon);
    GtkWidget *bar=gtk_dialog_get_header_bar(GTK_DIALOG(dialog));
    gtk_header_bar_set_show_close_button(GTK_HEADER_BAR(bar),TRUE);
    gtk_header_bar_set_decoration_layout(GTK_HEADER_BAR(bar),":close");
    GtkWidget *content=box(NULL,FALSE,0);
    gtk_container_set_border_width(GTK_CONTAINER(content),16);
    GtkWidget *body=scroll(gtk_dialog_get_content_area(GTK_DIALOG(dialog)),content);
    gtk_widget_set_can_focus(body,FALSE);
    GtkWidget *logo=gtk_image_new_from_pixbuf(brand_icon);
    gtk_box_pack_start(GTK_BOX(content),logo,FALSE,FALSE,4);
    center_text(content,"HavikShell Setup","about-title");
    center_text(content,"@cyberhavik","subtitle");
    GtkWidget *version=center_text(content,"v" SQ_VERSION,"version");
    gtk_widget_set_halign(version,GTK_ALIGN_CENTER);
    info_row(content,"Details","Choose a preset and review the changes before installing. Your login shell stays the same. Startup file backups are saved in ~/.local/state/astro-shell/.\n\nCustom lets you skip packages and downloads.\n\nLicense: MIT",NULL);
    info_row(content,"Support Questions",NULL,REPO "/issues?q=is%3Aissue");
    info_row(content,"Report an Issue",NULL,REPO "/issues/new");
    info_row(content,"Credits","Created by @cyberhavik and HavikShell contributors.\n\nThanks to GTK, VTE, Bash, Zsh, fzf, Starship, zoxide, tldr-pages and the Linux packaging community.",NULL);
    gtk_widget_show_all(dialog);
    gtk_dialog_run(GTK_DIALOG(dialog));
    gtk_widget_destroy(dialog);
}
static GtkWidget *center_text(GtkWidget *parent,const char *text,const char *name) {
    GtkWidget *l=label(parent,text,name);
    gtk_label_set_xalign(GTK_LABEL(l),.5);
    gtk_label_set_justify(GTK_LABEL(l),GTK_JUSTIFY_CENTER);
    return l;
}
int main(int argc, char **argv) {
    g_set_prgname("havikshell-setup");
    g_set_application_name("HavikShell Setup");
    gtk_init(&argc,&argv);
    char *exe=g_file_read_link("/proc/self/exe",NULL);
    if (!exe) return 1;
    base=g_path_get_dirname(exe);
    installer=g_build_filename(base,"install.sh",NULL);
    uninstaller=g_build_filename(base,"uninstall.sh",NULL);
    char *marker=g_build_filename(g_get_home_dir(),".local/share/astro-shell/.managed",NULL);
    managed=g_file_test(marker,G_FILE_TEST_IS_REGULAR);
    win=gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_window_set_title(GTK_WINDOW(win),"HavikShell Setup");
    gtk_window_set_default_size(GTK_WINDOW(win),700,550);
    gtk_window_set_position(GTK_WINDOW(win), GTK_WIN_POS_CENTER);
    g_signal_connect(win,"destroy",G_CALLBACK(gtk_main_quit),NULL);
    g_signal_connect(win,"delete-event",G_CALLBACK(close_window),NULL);
    if (geteuid()==0 || !g_file_test(installer,G_FILE_TEST_IS_REGULAR)) {
        message(geteuid()==0 ? "Open HavikShell Setup from your regular desktop account." : "Setup files are missing. Reinstall the desktop package.");
        return 1;
    }
    GtkCssProvider *css=gtk_css_provider_new();
    gtk_css_provider_load_from_path(css,g_build_filename(base,"style.css",NULL),NULL);
    gtk_style_context_add_provider_for_screen(gdk_screen_get_default(),GTK_STYLE_PROVIDER(css),GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
    GtkWidget *header=gtk_header_bar_new();
    gtk_header_bar_set_title(GTK_HEADER_BAR(header),"HavikShell Setup");
    gtk_header_bar_set_show_close_button(GTK_HEADER_BAR(header),TRUE);
    gtk_window_set_titlebar(GTK_WINDOW(win),header);
    GtkWidget *help=gtk_button_new_from_icon_name("help-about-symbolic",GTK_ICON_SIZE_BUTTON);
    gtk_widget_set_tooltip_text(help,"About HavikShell and backups");
    gtk_widget_set_name(help,"help");
    g_signal_connect(help,"clicked",G_CALLBACK(about),NULL);

    steps=gtk_label_new("");
    gtk_widget_set_name(steps,"steps");
    gtk_widget_set_valign(steps,GTK_ALIGN_CENTER);
    gtk_header_bar_pack_end(GTK_HEADER_BAR(header),steps);
    GtkWidget *outer=box(NULL,FALSE,16);
    gtk_container_set_border_width(GTK_CONTAINER(outer),20);
    gtk_widget_set_margin_start(outer,10);
    gtk_widget_set_margin_end(outer,10);
    gtk_container_add(GTK_CONTAINER(win),outer);
    GdkPixbuf *icon=gdk_pixbuf_new_from_file_at_scale(g_build_filename(base,"havikshell.svg",NULL),64,64,TRUE,NULL);
    brand_icon=gdk_pixbuf_new_from_file_at_scale(g_build_filename(base,"havikshell.svg",NULL),108,108,TRUE,NULL);
    if (brand_icon) {
        gtk_window_set_default_icon(brand_icon);
        gtk_window_set_icon(GTK_WINDOW(win),brand_icon);
        GdkPixbuf *small=gdk_pixbuf_scale_simple(brand_icon,24,24,GDK_INTERP_BILINEAR);
        gtk_header_bar_pack_start(GTK_HEADER_BAR(header),gtk_image_new_from_pixbuf(small));
        g_object_unref(small);
    }
    gtk_header_bar_pack_start(GTK_HEADER_BAR(header),help);
    stack=gtk_stack_new();
    gtk_stack_set_homogeneous(GTK_STACK(stack),FALSE);
    gtk_box_pack_start(GTK_BOX(outer),stack,TRUE,TRUE,0);
    GtkWidget *choose=box(NULL,FALSE,10);
    scroll(make_page("choose"),choose);
    GtkWidget *hero=box(choose,FALSE,7);
    gtk_widget_set_name(hero,"hero");
    GtkWidget *art=gtk_drawing_area_new();
    gtk_widget_set_size_request(art,252,68);
    g_signal_connect(art,"draw",G_CALLBACK(illustration),icon);
    gtk_box_pack_start(GTK_BOX(hero),art,FALSE,FALSE,0);
    center_text(hero,"Make your terminal your own","title");
    center_text(hero,"Search commands, jump between folders and try new colors.","subtitle");
    GtkWidget *chips=box(hero,TRUE,7);
    gtk_widget_set_halign(chips,GTK_ALIGN_CENTER);
    const char *tools[]={"Bash","Zsh","fzf","Starship","zoxide","Ptyxis"};
    for (int i=0;i<6;i++) label(chips,tools[i],"chip");
    GtkWidget *section=label(choose,"Choose your setup","heading");
    gtk_widget_set_margin_top(section,6);
    const char *titles[]={"Default","Custom","Developer Personal Config"};
    const char *descs[]={"Set up Bash and Zsh with search, navigation and desktop tools.",
                         "Choose your shells, downloads, media tools and colors.",
                         "Start with Zsh and the Campbell color palette in Ptyxis."};
    const char *tiles[]={"layers","sliders","code"};
    for (int i=0;i<3;i++) {
        options[i]=gtk_radio_button_new_from_widget(i ? GTK_RADIO_BUTTON(options[0]) : NULL);
        gtk_toggle_button_set_mode(GTK_TOGGLE_BUTTON(options[i]),FALSE);
        gtk_widget_set_name(options[i],"card");
        atk_object_set_name(gtk_widget_get_accessible(options[i]),titles[i]);
        atk_object_set_description(gtk_widget_get_accessible(options[i]),descs[i]);
        GtkWidget *row=box(NULL,TRUE,13);
        GtkWidget *tile=box(row,FALSE,0);
        gtk_widget_set_name(tile,tiles[i]);
        gtk_widget_set_valign(tile,GTK_ALIGN_CENTER);
        GtkWidget *drawing=gtk_drawing_area_new();
        gtk_widget_set_size_request(drawing,40,40);
        g_signal_connect(drawing,"draw",G_CALLBACK(glyph),GINT_TO_POINTER(i));
        gtk_box_pack_start(GTK_BOX(tile),drawing,FALSE,FALSE,0);
        GtkWidget *content=box(row,FALSE,4);
        gtk_box_set_child_packing(GTK_BOX(row),content,TRUE,TRUE,0,GTK_PACK_START);
        GtkWidget *top=box(content,TRUE,9);
        label(top,titles[i],"choice");
        if (i==0) label(top,"Recommended","badge");
        label(content,descs[i],"muted");
        GtkWidget *mark=label(row,"","mark");
        gtk_widget_set_valign(mark,GTK_ALIGN_CENTER);
        gtk_container_add(GTK_CONTAINER(options[i]),row);
        gtk_box_pack_start(GTK_BOX(choose), options[i],FALSE,FALSE,0);
    }
    GtkWidget *custom=box(NULL,FALSE,10);
    scroll(make_page("configure"),custom);
    label(custom,"Customize your terminal","heading");
    label(custom,"Select the shells you use. You can review everything before installing.","muted");
    label(custom,"Shell startup files","choice");
    GtkWidget *shell_row=box(custom,TRUE,8);
    gtk_box_set_homogeneous(GTK_BOX(shell_row),TRUE);
    const char *shell_labels[]={"Bash and Zsh","Bash only","Zsh only"};
    for (int i=0;i<3;i++) {
        shells[i]=gtk_radio_button_new_with_label_from_widget(
            i ? GTK_RADIO_BUTTON(shells[0]) : NULL,shell_labels[i]);
        gtk_widget_set_name(shells[i],"shell-choice");
        gtk_box_pack_start(GTK_BOX(shell_row),shells[i],TRUE,TRUE,0);
    }
    gtk_toggle_button_set_active(GTK_TOGGLE_BUTTON(shells[0]),TRUE);
    const char *checks[]={"System packages  ·  requires sudo or doas","Personal tools  ·  Starship, fonts, Antigravity CLI and Sofia",
        "Ptyxis appearance  ·  Catppuccin Mocha","Media tools  ·  MPV, yt-dlp, Chafa, FFmpeg, Flatpak and spotDL"};
    for(int i=0;i<4;i++){
        settings[i]=gtk_check_button_new_with_label(checks[i]);
        gtk_toggle_button_set_active(GTK_TOGGLE_BUTTON(settings[i]),TRUE);
        gtk_box_pack_start(GTK_BOX(custom),settings[i],FALSE,FALSE,0);
    }
    g_signal_connect(settings[0],"toggled",G_CALLBACK(package_toggle),NULL);
    label(custom,"Turn off system packages to install without administrator access.","muted");
    GtkWidget *summary=make_page("review");
    label(summary,"Review changes","heading");
    review=gtk_label_new(NULL);
    gtk_label_set_xalign(GTK_LABEL(review),0);
    gtk_label_set_yalign(GTK_LABEL(review),0);
    gtk_label_set_line_wrap(GTK_LABEL(review),TRUE);
    gtk_label_set_max_width_chars(GTK_LABEL(review),70);
    gtk_label_set_selectable(GTK_LABEL(review),TRUE);
    gtk_widget_set_name(review,"plan");
    scroll(summary,review);
    GtkWidget *output=make_page("progress");
    status=label(output,"","heading");
    terminal=vte_terminal_new();
    vte_terminal_set_size(VTE_TERMINAL(terminal),72,16);
    vte_terminal_set_scrollback_lines(VTE_TERMINAL(terminal),5000);
    g_signal_connect(terminal,"child-exited",G_CALLBACK(exited),NULL);
    scroll(output,terminal);
    GtkWidget *footer=box(outer,TRUE,10);
    remove_button=button(footer,"Uninstall…",G_CALLBACK(advance));
    gtk_widget_set_name(remove_button,"remove");
    gtk_box_pack_start(GTK_BOX(footer),gtk_label_new(NULL),TRUE,TRUE,0);
    back=button(footer,"Cancel",G_CALLBACK(previous));
    next=button(footer,"Continue",G_CALLBACK(advance));
    gtk_widget_set_name(next,"primary");
    gtk_widget_show_all(win);
    show_page(0);
    // Keep the portable runtime private to this process, including in the VTE child.
    if (g_getenv("SQ_PORTABLE_LIBS")) {
        const char *vars[]={"LD_LIBRARY_PATH","GSETTINGS_SCHEMA_DIR","GDK_PIXBUF_MODULE_FILE","XDG_DATA_DIRS"};
        for (unsigned i=0;i<G_N_ELEMENTS(vars);i++) {
            char *saved=g_strconcat("SQ_SAVED_",vars[i],NULL);
            if (g_getenv(saved)) g_setenv(vars[i],g_getenv(saved),TRUE);
            else g_unsetenv(vars[i]);
            g_unsetenv(saved);
            g_free(saved);
        }
        g_unsetenv("SQ_PORTABLE_LIBS");
    }
    gtk_main();
    return 0;
}
