package controller;

import java.io.IOException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.util.Csrf;

@WebFilter("/*")
public class SecurityFilter implements Filter {
    private static final SecureRandom NONCE_RANDOM = new SecureRandom();

    @Override public void init(FilterConfig config) { }
    @Override public void destroy() { }

    @Override
    public void doFilter(javax.servlet.ServletRequest request, javax.servlet.ServletResponse response,
            FilterChain chain) throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        httpRequest.setCharacterEncoding("UTF-8");
        HttpSession session = httpRequest.getSession(true);
        if (session.getAttribute("role") == null) { session.setAttribute("role", "guest"); }
        Csrf.token(session);
        byte[] nonceBytes = new byte[16];
        NONCE_RANDOM.nextBytes(nonceBytes);
        String styleNonce = Base64.getEncoder().encodeToString(nonceBytes);
        httpRequest.setAttribute("cspStyleNonce", styleNonce);

        httpResponse.setCharacterEncoding("UTF-8");
        httpResponse.setHeader("X-Content-Type-Options", "nosniff");
        httpResponse.setHeader("X-Frame-Options", "DENY");
        httpResponse.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
        httpResponse.setHeader("Content-Security-Policy", "default-src 'self'; img-src 'self' https: data:; style-src 'self' 'nonce-" + styleNonce + "'; form-action 'self'; frame-ancestors 'none'; base-uri 'self'");
        httpResponse.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");

        if ("POST".equalsIgnoreCase(httpRequest.getMethod())) {
            String expected = (String) session.getAttribute("csrfToken");
            String submitted = httpRequest.getParameter("csrfToken");
            if (expected == null || submitted == null
                    || !MessageDigest.isEqual(expected.getBytes("UTF-8"), submitted.getBytes("UTF-8"))) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ. Vui lòng tải lại trang.");
                return;
            }
        }
        chain.doFilter(request, response);
    }
}