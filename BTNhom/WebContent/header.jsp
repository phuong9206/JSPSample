<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.bean.User" %>
        <% User navUser=(User) session.getAttribute("user"); String csrfToken=(String)
            session.getAttribute("csrfToken"); String styleNonce=(String) request.getAttribute("cspStyleNonce"); %>
            <style nonce="<%= model.util.Html.escape(styleNonce) %>">
                body {
                    font-size: 18px;
                }

                button,
                input,
                select,
                textarea {
                    font: inherit;
                }

                .inline-form {
                    display: inline;
                }

                .account-header {
                    align-items: center;
                    display: flex;
                    gap: 1rem;
                }

                .account-header form {
                    margin: 0;
                }

                .button-row {
                    display: inline-block;
                    margin: 0 0.35rem 0.35rem 0;
                }

                .button-actions {
                    align-items: center;
                    display: flex;
                    gap: 0.4rem;
                }

                .link-button {
                    appearance: none;
                    background: none;
                    border: 0;
                    color: #00e;
                    cursor: pointer;
                    font: inherit;
                    padding: 0;
                    text-decoration: underline;
                }
            </style>
            <% if (navUser !=null) { %>
                <header class="account-header">
                    <span>Xin chào, <%= model.util.Html.escape(navUser.getFullName()) %></span>
                    <form action="logout" method="post" class="inline-form">
                        <input type="hidden" name="csrfToken" value="<%= model.util.Html.escape(csrfToken) %>">
                        <button type="submit" class="link-button">Thoát</button>
                    </form>
                </header>
                <% } %>