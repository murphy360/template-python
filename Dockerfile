# The image the tests run in (CI: test-docker) and the image that is published (CI: image).
# The checkout is mounted at /src when the tests run, so the editable install below finds your code there.
# Pinned by tag and digest: the build is the same every time, and Dependabot moves both together.
FROM python:3.15-slim@sha256:614f36057c9e5cc2d5e0f537d9e6986170e27bc010d05aefe969ab3e11da9f5f

WORKDIR /src
COPY pyproject.toml ./
COPY src ./src
# Installs the package and pytest. NEW PROJECT: add your runtime dependencies to pyproject.toml.
RUN pip install --no-cache-dir -e ".[test]"
COPY tests ./tests

# The image runs as a user of its own, not root, so a service started from it does too.
RUN useradd --create-home --uid 10001 app
USER app
# The tests write nothing into the code: the checkout CI mounts at /src belongs to another user.
ENV PYTHONDONTWRITEBYTECODE=1 PYTEST_ADDOPTS="-p no:cacheprovider"

# Running the image with no arguments runs the tests. NEW PROJECT: change this to start your service
# once you have one; CI runs the tests with its own command.
CMD ["pytest", "-q"]
