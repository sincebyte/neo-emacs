![img](https://img.shields.io/badge/neo_emacs-v3.1-green.svg)  ![img](https://img.shields.io/badge/based_on-doom_emacs-red.svg?color=3152A0)  ![img](https://img.shields.io/badge/macos-full_supported-red.svg?logo=macos&color=55C2E1) ![img](https://img.shields.io/badge/windows-almost_supported-red.svg?logo=windows&color=3498DB)  
![img](https://img.shields.io/badge/eclipse-jdt_1.27.1-red.svg?logo=eclipse&color=2C2255) ![img](https://img.shields.io/badge/supports-Emacs_27.1_to_31.0-red.svg?logo=gnuemacs&color=7F5AB6)  

![img](./images/pic202612006541.png)  


# About

Neo emacs is a configuration framework for GNU Emacs which is based on doom emacs and focuses on the java web application coding environment. Neo emacs has the following features:  

-   Code completion: Corfu is a modern, popup completion UI that works seamlessly with LSP backends like Eglot.
-   Agent-shell: A native Emacs shell to interact with LLM agents powered by ACP
-   Http client: verb a package for Emacs which allows you to organize and send HTTP requests.
-   DB client: clutch — Interactive Database Client for Emacs include redis.
-   Lsp client: eglot, a lightweight, stable, and ready to use out of the box .
-   Terminal emulator: Emacs-libvterm (vterm) is fully-fledged terminal emulator inside GNU Emacs based on libvterm.
-   Knowledge management system: Org-roam borrows principles from the Zettelkasten method, providing a solution for non-hierarchical note-taking.


# How to install


## Install emacs

> Most of the time, for safety you should install emacs by brew or complie it from source ,that will give you a better compatibility.  
> In other words, try not to install emacs throuht Free installation package like Gnu Emacs below.  

There have many emacs distribution,just choose one and install it.  

-   [EmacsPorts](https://github.com/railwaycat/homebrew-emacsmacport) is the best choice to run NeoEmcas on macos now.  
    
        brew tap railwaycat/emacsmacport
        brew install emacs-mac --with-natural-title-bar --with-mac-metal \
        --with-librsvg --with-starter --with-emacs-big-sur-icon --with-native-comp \
        defaults write org.gnu.Emacs TransparentTitleBar DARK \
        defaults write org.gnu.Emacs HideDocumentIcon kES
-   [Emacs-plus](https://github.com/d12frosted/homebrew-emacs-plus) which I used for a long time once.  
    
        brew tap d12frosted/emacs-plus
        brew install emacs-mac --with-natural-title-bar \
        --with-mac-metal --with-librsvg --with-starter \
        --with-emacs-big-sur-icon --
-   [Gnu-Emacs](https://www.gnu.org/software/emacs/) is the official emacs client which I used for windows platform.
-   [Source Code](https://git.savannah.gnu.org/cgit/emacs.git) Building form source which I use rarely.  
    building emacs with with source code  
    
        1    git clone git://git.savannah.gnu.org/emacs.git
        2    cd emacs
        3    git checkout emacs-28
        4    brew install libxml2
        5    make configure
        6    ./configure --with-native-compilation --with-modern-papirus-icon --with-no-titlebar
        7    make -j4
        8    make install
        9    open nextstep/Emacs.app

1.  bash

    After emacs installation, set environment variables which names EMACS ,this depends on your emacs exec path.  
    
        cp -rf /opt/homebrew/Cellar/emacs-plus@31/31.0.90/Emacs.app /Applications/
        export EMACS=/Applications/Emacs.app/Contents/MacOS/Emacs
        # config emacsclient
        export EMACS_APP=/opt/homebrew/Cellar/emacs-plus@31/31.0.90
        export PATH="$EMACS_APP/bin:$PATH"

2.  fish

        cp -rf /opt/homebrew/Cellar/emacs-plus@31/31.0.90/Emacs.app /Applications/
        set -x EMACS                /Applications/Emacs.app/Contents/MacOS/EMACS
        # config emacsclient
        set -x EMACS_APP            /opt/homebrew/Cellar/emacs-plus@31/31.0.90
        set PATH $EMACS_APP/bin $PATH


## emacs-plus custom patches

On macOS, the glass effect and a few UI tweaks need emacs-plus built with our own patches.  
The patches and `build.yml` live in this repo under [patches/emacs31/](./patches/emacs31/); the real config at `~/.config/emacs-plus/` is just a symlink to the repo.  

Set it up once:  

    ln -sfn ~/.doom.d/patches/emacs31/build.yml ~/.config/emacs-plus/build.yml

Then rebuild emacs-plus, and the patches are applied automatically:  

    brew reinstall emacs-plus@31


## Clone project

clone doom-emacs and neo-emacs from github.  

    git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
    git clone --depth 1 https://github.com/vanniuner/neo-emacs.git ~/.doom.d/


## Doom Install

Set up a vpn if you need it.  

    export http_proxy="ip:port"
    export https_proxy="ip:port"

Set your emacs cmd for doom install.  

    export EMACS= $YOUR EMACS CMD PATH$

Make sure there have Cmake lib or install it.  

-   Ubuntu  
    
        sudo apt install cmake
        sudo apt install libtool-bin
-   MacOs  
    
        brew install cmake libtool gnuplot d2 ripgrep fzf terrastruct/tap/tala graphviz vips

At last run below, this will take few minutes. And it depends on the quality of your network.  

    ~/.emacs.doom/bin/doom install
    ~/.emacs.doom/bin/doom.cmd install


# How to update


## For brew

    brew upgrade
    brew update && brew upgrade emacs-mac && brew cleanup emacs-mac


## For single package

Running straight-pull-package performs a git pull inside the package&rsquo;s repository at ~/.config/emacs/.local/straight/repos/PACKAGE/, and then you need to execute (doom/reload) (or M-x doom/reload) to recompile the source into .elc bytecode files (stored in ~/.config/emacs/.local/straight/build-EMACS\_VERSION/PACKAGE/) and reload the updated package, making the changes take effect.  

    sh doom sync


## For doom project

    export EMACS=/Applications/Emacs.app/Contents/MacOS/EMACS
    sh ~/.emacs.d/bin/doom upgrade
    sh ~/.emacs.d/bin/doom install
    sh ~/.emacs.d/bin/doom sync


# Patches


## transparent patch

It offer a window transparent solution which could transparent background but the font not.Note after install the patch, here have a alternative package to control the transparent value.  

    (use-package transwin
      :config
      (setq transwin-delta-alpha 5)
      (setq transwin-parameter-alpha 'alpha-background)
      :bind
      ("C-M-=" . transwin-inc)
      ("C-M--" . transwin-dec)
      ("C-M-0" . transwin-toggle))


## cursor animation

The awesome patch could make cursor more funny.But there have a bug,If you shift to full screen from a window state , there will remain a shadow of the current cursor which will stay here forever.I will make cursor in replace mode before shifting to full screen.This might makes it effect less more.  


## how to

Here have a [tutorial](https://neoemacs.com/posts/emacs-patches/) to apply patch if you are using emacs plus.  

1.  Put the patches file under to \`/opt/homebrew/Library/Taps/d12frosted/homebrew-emacs-plus/patches/emacs-30\`
2.  Modify \`/opt/homebrew/Library/Taps/d12frosted/homebrew-emacs-plus/Formula/emacs-plus@30.rb\`, around <span class="underline">local\_patch</span>.  
    There only have two terms to be filled in, one is patch name which referenced to the pathches directory, another is the pathchs \`sha256\` value.  
    
        #
        # Patches
        #
        opoo "The option --with-no-frame-refocus is not required anymore in emacs-plus@30." if build.with? "no-frame-refocus"
        local_patch "fix-window-role", sha: "1f8423ea7e6e66c9ac6dd8e37b119972daa1264de00172a24a79a710efcb8130"
        local_patch "system-appearance", sha: "9eb3ce80640025bff96ebaeb5893430116368d6349f4eb0cb4ef8b3d58477db6"
        local_patch "poll", sha: "31b76d6a2830fa3b6d453e3bbf5ec7259b5babf1d977b2bf88a6624fa78cb3e6" if build.with? "poll"
        local_patch "round-undecorated-frame", sha: "7451f80f559840e54e6a052e55d1100778abc55f98f1d0c038a24e25773f2874"
        local_patch "cursor-animation", sha: "812a934bd45dd4ee3311c1bc6681605364193bbd14ec05b9b847f9488bf989e2"
        local_patch "ns-alpha-background", sha: "6c174aff2602b64255ce8952f91302ede51e213be090f1b39e06913bbe0b086b"
    
    > Notic: above sha value is out of date
3.  Just install emacs plus, you could use \`brew reinstall\`


# Private setting

Customize your private setting config in the config.el ; use `setq`  


## Font setting

Before start up,install fonts in the <./neoemacs/font> directory firstly.  
Cause different platform have different font name,after font installed there need a adjustment based on the fact.  

1.  setting on macos

        (setq doom-font (font-spec :family "victor Mono" :size 19 ))
        (defun init-cjk-fonts()
          (dolist (charset '(kana han cjk-misc bopomofo))
            (set-fontset-font (frame-parameter nil 'font)
              charset (font-spec :family "HYXinRenWenSongW" :size 20))))
        (add-hook 'doom-init-ui-hook 'init-cjk-fonts)

2.  setting on windows

        (setq doom-font (font-spec :family "victor Mono Medium" :size 24))
        (defun init-cjk-fonts()
          (dolist (charset '(kana han cjk-misc bopomofo))
            (set-fontset-font (frame-parameter nil 'font)
              charset (font-spec :family "汉仪新人文宋W" :size 26))))
        (add-hook 'doom-init-ui-hook 'init-cjk-fonts)

3.  install all-the-icons

    For the icons font, we need do below  
    
    -   M-x install-package all-the-icons
    -   M-x all-the-icons-install-fonts
    -   M-x nerd-icons-install-fonts

4.  font sepcify by mode

    Use different font is a funny thing.The main idea to change font family is use `after-change-major-mode-hook`,unfortunately the implement do not fit doom big font.  
    
        (defun my-set-font-for-mode ()
          (cond
           ((derived-mode-p 'dired-mode)
            (setq-local face-remapping-alist '((default (:family "M PLUS Code Latin 50" :height 180) default))))
           ((derived-mode-p 'vterm-mode)
            (setq-local face-remapping-alist '((default (:family "Kode Mono" :height 160) default))))
           ))
        (add-hook 'after-change-major-mode-hook #'my-set-font-for-mode)
        
        (defun my-set-font-for-minibuffer ()
          (setq-local face-remapping-alist '((default (:family "M PLUS Code Latin 50" :height 170) default)))
          (redraw-frame (selected-frame)))
        (add-hook 'minibuffer-setup-hook #'my-set-font-for-minibuffer)

5.  require fonts

    Cause we are using multiple fonts ,here they are.  
    
    <table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
    
    
    <colgroup>
    <col  class="org-left" />
    
    <col  class="org-left" />
    </colgroup>
    <tbody>
    <tr>
    <td class="org-left">FONT NAME</td>
    <td class="org-left">USED</td>
    </tr>
    
    <tr>
    <td class="org-left">M PLUS Code Latin 50</td>
    <td class="org-left">dired mode</td>
    </tr>
    
    <tr>
    <td class="org-left">Kode Mono</td>
    <td class="org-left">vterm mode</td>
    </tr>
    
    <tr>
    <td class="org-left">JetBrains Mono</td>
    <td class="org-left">lsp mode</td>
    </tr>
    
    <tr>
    <td class="org-left">IBM Plex Mono</td>
    <td class="org-left">mode line which key</td>
    </tr>
    </tbody>
    </table>


## Basic setting

<table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
<caption class="t-bottom"><span class="table-number">Table 1:</span> neo-emacs basic setting</caption>

<colgroup>
<col  class="org-left" />

<col  class="org-left" />

<col  class="org-left" />

<col  class="org-left" />
</colgroup>
<tbody>
<tr>
<td class="org-left">variable</td>
<td class="org-left">default value</td>
<td class="org-left">config location</td>
<td class="org-left">description</td>
</tr>

<tr>
<td class="org-left">emacs-module-root</td>
<td class="org-left">/opt/homebrew/opt/emacs-plus@28/include</td>
<td class="org-left">config.el</td>
<td class="org-left">emcas module root</td>
</tr>

<tr>
<td class="org-left">display-line-numbers-type</td>
<td class="org-left">nil</td>
<td class="org-left">config.el</td>
<td class="org-left">show line number</td>
</tr>

<tr>
<td class="org-left">org-directory</td>
<td class="org-left">~/org/</td>
<td class="org-left">config.el</td>
<td class="org-left">org           root path</td>
</tr>

<tr>
<td class="org-left">rg-exec-path</td>
<td class="org-left">system path</td>
<td class="org-left">-</td>
<td class="org-left">-</td>
</tr>

<tr>
<td class="org-left">fd-exec-path</td>
<td class="org-left">system path</td>
<td class="org-left">-</td>
<td class="org-left">-</td>
</tr>

<tr>
<td class="org-left">dot-exec-path</td>
<td class="org-left">/opt/homebrew/bin/dot</td>
<td class="org-left">modules/neo-emacs/org/config.el</td>
<td class="org-left">dot           exec path</td>
</tr>

<tr>
<td class="org-left">pdflatex-exec-path</td>
<td class="org-left">/Library/TeX/texbin/pdflatex</td>
<td class="org-left">modules/neo-emacs/org/config.el</td>
<td class="org-left">pdflatex      exec path</td>
</tr>

<tr>
<td class="org-left">org-roam-directory</td>
<td class="org-left">~/org/org-roam</td>
<td class="org-left">modules/neo-emacs/org/config.el</td>
<td class="org-left">org roam      root path</td>
</tr>
</tbody>
</table>

> recentfile save default dir: ~/.emacs.d/.local/cache/recentf  


# Neoemacs modules


## Eglot

[read first](./modules/neo-emacs/eglot/readme.md)  
Download [jdt-language-server-1.22.0](https://www.eclipse.org/downloads/download.php?file=/jdtls/milestones/1.22.0/jdt-language-server-1.22.0-202304131553.tar.gz) make \`jdtls\` in your PATH so that eglot could find it.After that you could use all the features powered by eclipse.  

-   Generate eclipse files  
    Execute mvn command for generate eclipse .project & .classpath files on your project root path.  
    
        mvn eclipse:clean eclipse:eclipse
-   Shotcuts/Key binding  
    
    <table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
    <caption class="t-bottom"><span class="table-number">Table 2:</span> java mode key binding</caption>
    
    <colgroup>
    <col  class="org-left" />
    
    <col  class="org-left" />
    
    <col  class="org-left" />
    </colgroup>
    <tbody>
    <tr>
    <td class="org-left">KEY</td>
    <td class="org-left">FUNCTION</td>
    <td class="org-left">DESCRIPTION</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC c i</td>
    <td class="org-left">find-implementations</td>
    <td class="org-left">find where sub class definition</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC c f</td>
    <td class="org-left">formart buffer/region</td>
    <td class="org-left">goto type definition</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC c a</td>
    <td class="org-left">lsp-execute-code-action</td>
    <td class="org-left">code action</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC c d</td>
    <td class="org-left">lsp-jump-definition</td>
    <td class="org-left">jump to where symbol definition</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC c D</td>
    <td class="org-left">lsp-jump-reference</td>
    <td class="org-left">jump to where symbol referenced</td>
    </tr>
    
    <tr>
    <td class="org-left">; i</td>
    <td class="org-left">lsp-java-organize-imports</td>
    <td class="org-left">import require package</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC t s</td>
    <td class="org-left">lsp-workspace-restart</td>
    <td class="org-left">restart lsp server</td>
    </tr>
    </tbody>
    </table>
-   How to upgrade jdtls  
    1.  Customization your own eclipse jdtls project version by replace it&rsquo;s binary pacage.
    2.  Download the lastest jdt-language-server from <https://download.eclipse.org/jdtls/milestones>.
    3.  Replace it in your bash/zsh/fish

<div class="notice-info" id="org2e8c9ce">
<p>
You could config jdk version and lombok in jdtls python source code.<br />
</p>

</div>


## Agent-shell

[read first](./modules/neo-emacs/agentshell/readme.md)  
agent shell A native Emacs shell to interact with LLM agents powered by ACP.  
With agent-shell, you can interact with any ACP-driven agent like:  
Claude Agent (Anthropic)  
Codex (OpenAI)  
Gemini CLI (Google)  
Goose  
Grok Build (xAI)  
Cursor  
Kimi Code CLI  
CodeBuddy  
Kiro CLI  
Qwen Code  
Auggie  
Mistral Vibe  
Factory Droid  
Pi  
Oh My Pi  
Opencode  

-   shortcuts/Key binding  
    
    <table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
    
    
    <colgroup>
    <col  class="org-left" />
    
    <col  class="org-left" />
    
    <col  class="org-left" />
    </colgroup>
    <tbody>
    <tr>
    <td class="org-left">KEY</td>
    <td class="org-left">FUNCTION</td>
    <td class="org-left">DESCRIPTION</td>
    </tr>
    
    <tr>
    <td class="org-left">spc d a</td>
    <td class="org-left">(open-opencode-session-in-right-window)</td>
    <td class="org-left">new opencode agent session</td>
    </tr>
    
    <tr>
    <td class="org-left">spc d c</td>
    <td class="org-left">(open-cursor-session-in-right-window)</td>
    <td class="org-left">new cursor agent session</td>
    </tr>
    
    <tr>
    <td class="org-left">C-c RET</td>
    <td class="org-left">(agent-shell-set-session-mode &amp;optional ON-SUCCESS)</td>
    <td class="org-left">set session mode plan/build</td>
    </tr>
    
    <tr>
    <td class="org-left">g v</td>
    <td class="org-left">(agent-shell-set-session-model &amp;optional ON-SUCCESS)</td>
    <td class="org-left">set session model gpt/deepseek</td>
    </tr>
    
    <tr>
    <td class="org-left">\/</td>
    <td class="org-left">agent skill</td>
    <td class="org-left">choose agent skill</td>
    </tr>
    </tbody>
    </table>


## Vterm Shell

You&rsquo;d better install vterm in a terminal environment case there might have error incompatible architecture.  

<div class="notice-warning" id="org20954f0">
<p>
Vterm is not available on windows.<br />
Thus windows user have to use eshell as a downgrade plan.<br />
</p>

</div>

1.  Install vterm

    You&rsquo;d better install vterm in a terminal environment case there might have error incompatible architecture.  
    If vterm complie failed in emacs, we could complie it manually.  
    
        cd .emacs.d/.local/straight/build/vterm/
        mkdir -p build
        # install cmake and libtool-bin
        brew install cmake libtool
        mkdir -p build
        cd build
        cmake ..
        make

2.  Fish shell optimize

    If you are using fish shell ,fortunately there have some optimize config prepared for you.  
    
    -   feature:  
        -   use fish shell on emacs vterm.
        -   use command \`ff\` %anyfile% on vterm will open %anyfile% in a new emacs buffer.It&rsquo;s very useful.  
            
                if [ "$INSIDE_EMACS" = 'vterm' ]
                    function clear
                        vterm_printf "51;Evterm-clear-scrollback";
                        tput clear;
                    end
                end
                function vterm_cmd --description 'Run an Emacs command among the ones been defined in vterm-eval-cmds.'
                    set -l vterm_elisp ()
                    for arg in $argv
                        set -a vterm_elisp (printf '"%s" ' (string replace -a -r '([\\\\"])' '\\\\\\\\$1' $arg))
                    end
                    vterm_printf '51;E'(string join '' $vterm_elisp)
                end
                function ff
                    set -q argv[1]; or set argv[1] "."
                    vterm_cmd find-file (realpath "$argv")
                end
    -   http proxy  
        In fact there have two different config ,first one for vterm and another for emacs inner plugins.  
        In vterm the http proxy be effected by \`~/.config/fish/config.fish\`,you could config it like this.  
        
            set -x http_proxy       http://vpn.local.com:10887
            set -x https_proxy      http://vpn.local.com:10887
            set -x no_proxy         ".aliyun.com,192.168.0.0/16,137.239.155.184"
        
        When you are using emacs lisp program such as restclient, you could config proxy like this.  
        The difference is wildcard  
        
            (defun convert-to-regex (str)
            (let* ((joined (replace-regexp-in-string "," "\\\\|" str))
                    (wrapped (concat "^\\(" joined "\\)")))
            wrapped))
            (setq url-proxy-services `(("http" ."vpn.local.com:10887")
                                    ("https" ."vpn.local.com:10887")
                                    ("no_proxy" . ,(convert-to-regex ".*aliyun.com,192.168.0.0/16,137.239.155.184"))))
    -   display command&rsquo;s time  
        
            funced fish_right_prompt -i
            function fish_right_prompt
                echo -n (date +"%H:%M:%S ")
            end
            funcsave fish_right_prompt

3.  Usage

    -   Being with eshell  
        Eshell have a most wanted feature was **quickrun-eshell** which have a fast reload function after shell is runinng,you just use `C-c C-c` to stop it and use **r** to return you shell script file.It&rsquo;s pretty convenient.
    -   Key Binding  
        
        <table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
        
        
        <colgroup>
        <col  class="org-left" />
        
        <col  class="org-left" />
        
        <col  class="org-left" />
        </colgroup>
        <tbody>
        <tr>
        <td class="org-left">KEY</td>
        <td class="org-left">FUNCTION</td>
        <td class="org-left">DESCRIPTION</td>
        </tr>
        
        <tr>
        <td class="org-left">SPC v v</td>
        <td class="org-left">projectile-run-vterm</td>
        <td class="org-left">open vterm window base on the project root path</td>
        </tr>
        
        <tr>
        <td class="org-left">SPC v p</td>
        <td class="org-left">vterm-send-start</td>
        <td class="org-left">enable vterm screen roll</td>
        </tr>
        
        <tr>
        <td class="org-left">SPC v s</td>
        <td class="org-left">vterm-send-stop</td>
        <td class="org-left">disable vterm screen roll</td>
        </tr>
        </tbody>
        </table>


## Clutch mode

-   The privacy configuration  
    In here you could save any connections in your setting config.  
    But where should the setting located especially for our Emacs config project with a public github repository? There have a privacy path which is excluded in the public repository named **user-private-dir**, You could config your connection&rsquo;s account/password here for safely.  
    There default load a db-work module which having your privacy config .  
    
        (add-to-list 'load-path user-private-dir )
        (use-package! db-work                    )
-   Config your particular db connection  
    
         (setq clutch-connection-alist
               '(("test"  . (:backend mysql
                                   :host "127.0.0.1" :port 3306
                                   :user "root" :password "****"
                                   :database "test"
                                   :connect-timeout 5
                                   :read-idle-timeout 60))))
        (provide 'db-work)
-   Write Sql file  
    Before try to use clutch , firstly create a sql file which named with a suffix **.sql**, cause emacs will turn on the clutch-mode so that clutch could works well. And then use `SPC e c` to connect a particular database which you have configurated. Emacs will popup a minibuffer listing candidates which show you the **connection-name**.  
    Secondarily, write your testing sql content which surrounded by a tag, cause we have configurated **:separator** by a syntax meaning tag in order to execute a single sql rather than to choose it.For sure you could make any comment with the tag&rsquo;s schema.  
    Further more, you could use delimiter sign for batch execution. the delimiter could customization by any character.  
    Finnaly, use `C-c C-c` to execute it. It&rsquo;s just execute the content which surrounded by a tag in your cusor.  
    
        1     <SELECT name='select all org'>
        2     SELECT * FROM TABLE_ORG
        3     </SELECT>
        4     <SELECT>
        5     delimiter ;
        6     COMMENT ON COLUMN TABLE_ORG.PROJECT_CODE IS '项目编码';
        7     COMMENT ON COLUMN TABLE_ORG.PERIOD IS '期间';
        8     </SELECT>
-   key binding  
    
    <table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
    
    
    <colgroup>
    <col  class="org-left" />
    
    <col  class="org-left" />
    
    <col  class="org-left" />
    </colgroup>
    <tbody>
    <tr>
    <td class="org-left">KEY</td>
    <td class="org-left">FUNCTION</td>
    <td class="org-left">description</td>
    </tr>
    
    <tr>
    <td class="org-left">SPC e c</td>
    <td class="org-left">clutch-connection</td>
    <td class="org-left">choose connection with ivy</td>
    </tr>
    
    <tr>
    <td class="org-left">C-c C-c</td>
    <td class="org-left">my-clutch-exec-xml-inner</td>
    <td class="org-left">execute the sql</td>
    </tr>
    
    <tr>
    <td class="org-left">?</td>
    <td class="org-left">clutch-dispatch</td>
    <td class="org-left">clutch menu</td>
    </tr>
    </tbody>
    </table>


## Input method

[shift system input method on macos](https://neoemacs.com/posts/emacs_%E5%88%87%E6%8D%A2%E7%B3%BB%E7%BB%9F%E8%BE%93%E5%85%A5%E6%B3%95/)  


## Org mode

[futher more org readme](./modules/neo-emacs/org/readme.md)  

1.  Install Dependency

    There have some third party lib we need prepare.  
    
    1.  d2 diagram
    
        [d2 installation](https://github.com/terrastruct/d2/blob/master/docs/INSTALL.md)  
        
            alias ds2 "/opt/homebrew/bin//d2 --sketch --animate-interval=1400 -l elk -c --pad 0"
            alias d2 "/opt/homebrew/bin//d2 --pad 0 --layout tala "

2.  Image to base64

    No need to sent images files of the source.  
    The embedded base64 image make to distribute your html documentation more easily.  

3.  Optimize Line Number

    Just hidden the colon after line number character.  
    Modify \`~/.emacs.d/.local/straight/repos/org/lisp/ox-html.el\`.  
    
        1  (let* ((code-lines (split-string code "\n"))
        2     (code-length (length code-lines))
        3     (num-fmt
        4  	(and num-start
        5  	     (format "%%%ds "
        6  	     (format "%(add-hook 'code-review-mode-hook
        7          (lambda ()
        8            ;; include *Code-Review* buffer into current workspace
        9            (persp-add-buffer (current-buffer))))%%ds: "

4.  Image Directory

    Cause org mode html export program  need a image directory locate at org root directory.  
    Highly recommended:  
    Use `ln` making an mirror of the directory.  
    Make the image directory as your screenshot file&rsquo;s saving location.  
    
        ln -s ~/org/org-roam/image any_where/image


## Verb mode

Verb is a new package for http client,becase the restclient is out of date and the author no longger maintain it on github.Fortunately there have a alternative one named verb which is more powerful and customizable. Verb support url template which makes you change different environment more conveniently.Also verb supports variables and picture query and upload.In org mode start verb just use \`C-c C-r\` as a previous command,example \`C-c C-r C-f\` will execute http request with your config,So verb is really fancy right?  


## Bookmark

-   set a particular location for bookmark  
    
        (setq bookmark-default-file "~/org/org-roam/command/doom/config/bookmark")
-   key binding  
    
    <table border="2" cellspacing="0" cellpadding="6" rules="groups" frame="hsides">
    
    
    <colgroup>
    <col  class="org-left" />
    
    <col  class="org-left" />
    </colgroup>
    <tbody>
    <tr>
    <td class="org-left">key</td>
    <td class="org-left">binding</td>
    </tr>
    
    <tr>
    <td class="org-left">Spc-Ent</td>
    <td class="org-left">select a bookmark</td>
    </tr>
    
    <tr>
    <td class="org-left">Spc b m</td>
    <td class="org-left">set a bookmark</td>
    </tr>
    
    <tr>
    <td class="org-left">Spc b M</td>
    <td class="org-left">delete a bookmark</td>
    </tr>
    </tbody>
    </table>


## Elpa Offline

rsync -avz rsync://mirrors.tuna.tsinghua.edu.cn/elpa ~/soft/emacs-elpa  

    (setq configuration-layer--elpa-archives
          '(("melpa-cn" . "/soft/emacs-elpa/melpa/")
            ("org-cn"   . "/soft/emacs-elpa/org/")
            ("gnu-cn"   . "/soft/emacs-elpa/gnu/")
            ("marmalade-cn"   . "/soft/emacs-elpa//marmalade/")))

as a full stack developer u need vue support, so here it comes.  

    npm install vls -g


## startup workspace

You could customization startup inital workspace and their buffer.No need to open it every time.  

    (setq +workspaces-main " SSH")
    (defun open-my-workspaces ()
      (interactive)
      (+workspace/new " IDE")
      (find-file "yourexpect.java")
      (+workspace/new " SQL")
      (find-file "yourexpect.sql")
      (+workspace/new " HTTP")
      (find-file "yourexpect.http")
      (+workspace/new "󱗃 ORG")
      (find-file "yourexpect.org"))
    (add-hook 'window-setup-hook #'open-my-workspaces)


# About the Release (No longer Maintain 😢)

This step can help you compile neo emacs faster,It only takes 3 minutes to install using the release package on my Mac laptop. Otherwise it would take me 15 minutes. The release installation package is a better choice for users with unstable networks and those who need to frequently reinstall neoemacs.  
Release package contains the git repository of related dependencies.The compiled directory files are removed and the .git directory is retained,So that you can perform subsequent upgrades.  
I will update the Release package once a month, And test them in advance and revise them for compatibility with upstream projects.  


# Customize Farther

For customize farther, there have some documentation you need read.  
<https://neoemacs.com/>  
<https://github.com/hlissner/doom-emacs/blob/master/docs/getting_started.org>  
<https://github.com/BurntSushi/ripgrep>  
<https://github.com/junegunn/fzf>  
<https://github.com/kostafey/ejc-sql>  
<https://leiningen.org/>  
<https://plantuml.com/>  
<https://github.com/emacs-lsp/lsp-java>  
<https://projectlombok.org/>  
<https://github.com/DogLooksGood/emacs-rime>  
<https://github.com/be5invis/Sarasa-Gothic>  
<https://github.com/akicho8/string-inflection>  
<https://raw.githubusercontent.com/alibaba/p3c/master/p3c-formatter/eclipse-codestyle.xml>  
<https://www.tug.org/mactex/>  

